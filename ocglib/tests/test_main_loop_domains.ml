(** Tests that other OCaml domains keep running while a GLib main loop waits for
    events.

    The other domain allocates, because that is when it could stop: all domains
    take part in a garbage collection, and wait for one that doesn't respond.

    This is a separate program because domains need OCaml 5. [Test_main_loop]
    covers threads. *)

open Alcotest
open Main_loop_helpers

let run_with_domain () =
  let domains = ref [] in
  let has_finished =
    run_until (fun finish ->
        let work () =
          allocate_for_a_while ();
          finish ()
        in
        domains := [ Domain.spawn work ])
  in
  List.iter Domain.join !domains;
  has_finished

let test_domain_runs () =
  check bool "the domain finished while the loop was idle" true
    (run_with_domain ())

(* The callback doesn't allocate, so this domain doesn't notice that the other one
   wants to collect garbage. *)
let test_busy_loop () =
  let busy = Glib.Idle.add (fun () -> true) in
  let has_finished = run_with_domain () in
  Glib.Idle.remove busy;
  check bool "the domain finished while the loop was busy" true has_finished

let test_loop_on_second_domain () =
  check bool "the domain finished while the loop was idle" true
    (Domain.join (Domain.spawn run_with_domain))

(* [use_context] owns the main context for a moment each time. *)
let test_context_in_use use_context () =
  let is_done = Atomic.make false in
  let work () =
    while not (Atomic.get is_done) do
      ignore (use_context () : bool)
    done
  in
  let domain = Domain.spawn work in
  (* Either domain can run this, so it has to go on. *)
  let timeout = Glib.Timeout.add ~ms:1 ~callback:(fun () -> true) () in
  let failures = ref 0 in
  for _ = 1 to 200 do
    match Glib.Main.iteration true with
    | (_ : bool) -> ()
    | exception Failure _ -> incr failures
  done;
  Atomic.set is_done true;
  Domain.join domain;
  Glib.Timeout.remove timeout;
  check int "passes that failed" 0 !failures

let () =
  run "Main loop with domains"
    [
      ( "Waiting",
        [
          test_case "another domain runs while the loop waits" `Quick
            test_domain_runs;
          test_case "another domain runs while the loop is busy" `Quick
            test_busy_loop;
          test_case "the loop runs on the second domain" `Quick
            test_loop_on_second_domain;
        ] );
      ( "Main context in use",
        [
          test_case "another domain checks for events" `Quick
            (test_context_in_use Glib.Main.pending);
          test_case "another domain runs single passes" `Quick
            (test_context_in_use (fun () -> Glib.Main.iteration false));
        ] );
    ]
