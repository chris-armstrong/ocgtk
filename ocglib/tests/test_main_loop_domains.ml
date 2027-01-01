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

let test_loop_on_second_domain () =
  check bool "the domain finished while the loop was idle" true
    (Domain.join (Domain.spawn run_with_domain))

let () =
  run "Main loop with domains"
    [
      ( "Waiting",
        [
          test_case "another domain runs while the loop waits" `Quick
            test_domain_runs;
          test_case "the loop runs on the second domain" `Quick
            test_loop_on_second_domain;
        ] );
    ]
