(** Tests that a program keeps working while its GLib main loop waits for
    events.

    They cover other OCaml threads, Unix signals, callbacks that GDK runs during
    the wait on macOS, exceptions in callbacks, and wrong arguments.

    [Test_main_loop_domains] covers other domains, because they need OCaml 5.
    The tests of ocgtk cover the loop of an application. *)

open Alcotest
open Main_loop_helpers

external poll_like_gdk_on_macos : replaces_ocglib:bool -> unit
  = "ml_test_poll_like_gdk_on_macos"

external restore_poll : unit -> unit = "ml_test_restore_poll"
external main_depth : unit -> int = "ml_test_main_depth"
external raise_sigint : unit -> unit = "ml_test_raise_sigint" [@@noalloc]

exception Callback_failed

let add_timeout ms callback =
  ignore (Glib.Timeout.add ~ms ~callback () : Glib.Timeout.id)

let test_thread_runs () =
  let threads = ref [] in
  let has_finished =
    run_until (fun finish ->
        let work () =
          allocate_for_a_while ();
          finish ()
        in
        threads := [ Thread.create work () ])
  in
  List.iter Thread.join !threads;
  check bool "the thread finished while the loop was idle" true has_finished

(* The callback doesn't allocate, so OCaml can't pause it. *)
let test_busy_loop () =
  let threads = ref [] in
  let busy = Glib.Idle.add (fun () -> true) in
  let has_finished =
    run_until ~timeout_ms:5000 (fun finish ->
        let work () =
          for _ = 1 to 5 do
            allocate_for_a_while ();
            Thread.yield ()
          done;
          finish ()
        in
        threads := [ Thread.create work () ])
  in
  Glib.Idle.remove busy;
  List.iter Thread.join !threads;
  check bool "the thread finished while the loop was busy" true has_finished

let test_nested_loop () =
  let threads = ref [] in
  let has_finished = ref false in
  let outer_finished =
    run_until (fun finish_outer ->
        add_timeout 1 (fun () ->
            has_finished :=
              run_until (fun finish ->
                  let work () =
                    allocate_for_a_while ();
                    finish ()
                  in
                  threads := [ Thread.create work () ]);
            finish_outer ();
            false))
  in
  List.iter Thread.join !threads;
  check bool "the thread finished during the inner loop" true !has_finished;
  check bool "the outer loop went on" true outer_finished

let test_second_loop () =
  let outcome = Atomic.make None in
  let threads = ref [] in
  let has_finished =
    run_until (fun finish ->
        (* The thread has to start after the loop. *)
        add_timeout 1 (fun () ->
            let work () =
              let loop = Glib.Main.create false in
              (match Glib.Main.run loop with
              | () -> Atomic.set outcome (Some "returned")
              | exception Failure message -> Atomic.set outcome (Some message));
              finish ()
            in
            threads := [ Thread.create work () ];
            false))
  in
  List.iter Thread.join !threads;
  check bool "the first loop went on" true has_finished;
  check (option string) "the second loop failed"
    (Some "another thread is already running the main loop")
    (Atomic.get outcome)

(* The first loop has quit, but the callback that made it quit is still
   running. *)
let test_next_loop () =
  let outcome = Atomic.make None in
  let first = Glib.Main.create false in
  let second = Glib.Main.create false in
  let run_second () =
    add_timeout 1 (fun () ->
        Glib.Main.quit second;
        not (Glib.Main.is_running second));
    Atomic.set outcome
      (match Glib.Main.run second with
      | () -> Some "returned"
      | exception Failure message -> Some message)
  in
  let threads = ref [] in
  add_timeout 1 (fun () ->
      Glib.Main.quit first;
      threads := [ Thread.create run_second () ];
      Thread.delay 0.05;
      false);
  Glib.Main.run first;
  List.iter Thread.join !threads;
  check (option string) "the next loop waited for the first" (Some "returned")
    (Atomic.get outcome)

(* The first loop runs the timeout that makes the second one quit. *)
let test_quit_while_waiting () =
  let second = Glib.Main.create false in
  let has_returned = Atomic.make false in
  let run_second () =
    Glib.Main.run second;
    Atomic.set has_returned true
  in
  let threads = ref [] in
  let first_finished =
    run_until (fun finish ->
        add_timeout 1 (fun () ->
            threads := [ Thread.create run_second () ];
            false);
        add_timeout 50 (fun () ->
            Glib.Main.quit second;
            false);
        add_timeout 200 (fun () ->
            finish ();
            false))
  in
  let returned = Atomic.get has_returned in
  (* Ends the second loop if it started after all. *)
  if not returned then
    add_timeout 1 (fun () ->
        Glib.Main.quit second;
        false);
  List.iter Thread.join !threads;
  check bool "the first loop went on" true first_finished;
  check bool "the second loop returned" true returned

let test_exception_in_timeout () =
  let calls = ref 0 in
  let has_finished =
    run_until (fun finish ->
        add_timeout 1 (fun () ->
            incr calls;
            raise Callback_failed);
        add_timeout 50 (fun () ->
            finish ();
            false))
  in
  check bool "the loop went on" true has_finished;
  check int "the callback was removed" 1 !calls;
  check int "GLib knows that the callback has ended" 0 (main_depth ())

let test_exception_in_idle () =
  let has_finished =
    run_until (fun finish ->
        ignore (Glib.Idle.add (fun () -> raise Callback_failed) : Glib.Idle.id);
        add_timeout 20 (fun () ->
            finish ();
            false))
  in
  check bool "the loop went on" true has_finished

(* Both idle callbacks run in the same pass, and the signal arrives as the first
   one ends. *)
let test_exception_between_callbacks () =
  let handler = Sys.Signal_handle (fun _ -> raise Callback_failed) in
  let previous = Sys.signal Sys.sigint handler in
  Fun.protect ~finally:(fun () -> Sys.set_signal Sys.sigint previous)
  @@ fun () ->
  let calls = ref 0 in
  let has_finished =
    run_until ~timeout_ms:1000 (fun finish ->
        let send () =
          raise_sigint ();
          false
        in
        let count () =
          allocate_for_a_while ();
          incr calls;
          if !calls = 3 then finish ();
          !calls < 3
        in
        ignore (Glib.Idle.add send : Glib.Idle.id);
        ignore (Glib.Idle.add count : Glib.Idle.id))
  in
  check bool "the second callback stayed" true has_finished

let test_destroyed_loop () =
  let loop = Glib.Main.create false in
  Glib.Main.destroy loop;
  Glib.Main.destroy loop;
  Gc.full_major ();
  Glib.Main.quit loop;
  check bool "is running" false (Glib.Main.is_running loop);
  check_raises "run"
    (Invalid_argument "Glib.Main.run: the loop has been destroyed") (fun () ->
      Glib.Main.run loop)

let test_timeout_range () =
  let add ms =
    Glib.Timeout.remove (Glib.Timeout.add ~ms ~callback:(fun () -> false) ())
  in
  let message = "Glib.Timeout.add: ms must be between 0 and 4294967295" in
  check_raises "negative" (Invalid_argument message) (fun () -> add (-1));
  if Sys.word_size = 64 then (
    let largest = (Int32.to_int Int32.max_int * 2) + 1 in
    add largest;
    check_raises "too large" (Invalid_argument message) (fun () ->
        add (largest + 1)))

(* Sends SIGUSR1 to an idle main loop, whose thread has to handle it because the
   sending thread blocks the signal. Returns whether [handler] was called before
   the loop had anything else to do, and whether the loop went on. *)
let signal_idle_loop handler =
  let is_handled = Atomic.make false in
  let handle signal =
    Atomic.set is_handled true;
    handler signal
  in
  let previous = Sys.signal Sys.sigusr1 (Sys.Signal_handle handle) in
  let was_handled_first = Atomic.make false in
  let threads = ref [] in
  let has_finished =
    run_until (fun finish ->
        let work () =
          ignore (Thread.sigmask Unix.SIG_BLOCK [ Sys.sigusr1 ] : int list);
          Thread.delay 0.05;
          Unix.kill (Unix.getpid ()) Sys.sigusr1;
          let attempts = ref 0 in
          while (not (Atomic.get is_handled)) && !attempts < 200 do
            incr attempts;
            Thread.delay 0.01
          done;
          Atomic.set was_handled_first (Atomic.get is_handled);
          finish ()
        in
        threads := [ Thread.create work () ])
  in
  List.iter Thread.join !threads;
  Sys.set_signal Sys.sigusr1 previous;
  (Atomic.get was_handled_first, has_finished)

let check_unix_signal handler () =
  if Sys.win32 then skip ();
  let was_handled_first, has_finished = signal_idle_loop handler in
  check bool "the handler ran" true was_handled_first;
  check bool "the loop went on" true has_finished;
  check int "GLib knows that the callback has ended" 0 (main_depth ())

(* ocglib replaces the poll function before GDK does when a loop runs before the
   display is open. *)
let test_callback_while_waiting ~replaces_ocglib () =
  ignore (run_until (fun finish -> finish ()) : bool);
  poll_like_gdk_on_macos ~replaces_ocglib;
  Fun.protect ~finally:restore_poll @@ fun () ->
  let calls = ref 0 in
  let threads = ref [] in
  let has_finished =
    run_until (fun finish ->
        add_timeout 1 (fun () ->
            incr calls;
            ignore (Sys.opaque_identity (List.init 1000 string_of_int));
            if !calls < 3 then true else raise Callback_failed);
        let work () =
          allocate_for_a_while ();
          while !calls < 3 do
            Thread.yield ()
          done;
          finish ()
        in
        threads := [ Thread.create work () ])
  in
  List.iter Thread.join !threads;
  check bool "the thread finished" true has_finished;
  check int "callbacks" 3 !calls

let () =
  run "Main loop"
    [
      ( "Waiting",
        [
          test_case "another thread runs while the loop waits" `Quick
            test_thread_runs;
          test_case "another thread runs while a nested loop waits" `Quick
            test_nested_loop;
          test_case "another thread runs while the loop is busy" `Quick
            test_busy_loop;
          test_case "a Unix signal is handled while the loop waits" `Quick
            (check_unix_signal ignore);
        ] );
      ( "Callbacks while waiting",
        [
          test_case "GDK replaces the poll function first" `Quick
            (test_callback_while_waiting ~replaces_ocglib:false);
          test_case "GDK replaces the poll function last" `Quick
            (test_callback_while_waiting ~replaces_ocglib:true);
        ] );
      ( "Errors",
        [
          test_case "a second loop on another thread fails" `Quick
            test_second_loop;
          test_case "a loop on another thread can follow one that ends" `Quick
            test_next_loop;
          test_case "a loop can quit before it starts" `Quick
            test_quit_while_waiting;
          test_case "an exception in a timeout removes it" `Quick
            test_exception_in_timeout;
          test_case "an exception in an idle callback is caught" `Quick
            test_exception_in_idle;
          test_case "an exception in a Unix signal handler is caught" `Quick
            (check_unix_signal (fun _ -> raise Callback_failed));
          test_case "a signal between two callbacks removes neither" `Quick
            test_exception_between_callbacks;
          test_case "a destroyed loop can't run" `Quick test_destroyed_loop;
          test_case "timeout intervals are checked" `Quick test_timeout_range;
        ] );
    ]
