(** Tests that other OCaml threads run while an application waits for events.

    [Application.run] enters the main loop in GIO's code instead of ocglib's, so
    ocglib can only change how the loop waits once it is running. The tests of
    ocglib cover the other ways to run a loop. *)

open Alcotest
open Ocgtk

let allocate_for_a_while () =
  for _ = 1 to 200 do
    ignore (Sys.opaque_identity (List.init 5000 string_of_int))
  done

let test_thread_runs =
  Gtk_test_helpers.require_gtk @@ fun () ->
  let app =
    Application.new_ (Some "org.ocgtk.test.application_loop") [ `NON_UNIQUE ]
  in
  let has_finished = Atomic.make false in
  let threads = ref [] in
  let activate () =
    app#add_window (Window.new_ ());
    let quit () =
      app#quit ();
      false
    in
    let work () =
      allocate_for_a_while ();
      Atomic.set has_finished true;
      ignore (Glib.Idle.add quit : Glib.Idle.id)
    in
    let start_work () =
      threads := [ Thread.create work () ];
      false
    in
    ignore (Glib.Timeout.add ~ms:100 ~callback:start_work () : Glib.Timeout.id);
    ignore (Glib.Timeout.add ~ms:10_000 ~callback:quit () : Glib.Timeout.id)
  in
  ignore (app#on_activate ~callback:activate ());
  let status = app#run None in
  let has_finished = Atomic.get has_finished in
  List.iter Thread.join !threads;
  check int "exit status" 0 status;
  check bool "the thread finished while the application was idle" true
    has_finished

let () =
  run "Application main loop"
    [
      ( "Waiting",
        [
          test_case "another thread runs while the application waits" `Quick
            test_thread_runs;
        ] );
    ]
