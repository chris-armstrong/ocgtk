(* Runs the GLib main loop in this domain and Eio in a second one. Needs no
   display. *)

open Ocglib
open Eio_domains

let timeout_ms = 30_000

(* Runs the main loop until [is_done], which it checks after each event. *)
let run_loop_until is_done =
  let timed_out = ref false in
  let timer =
    Glib.Timeout.add ~ms:timeout_ms
      ~callback:(fun () ->
        timed_out := true;
        true)
      ()
  in
  while not (is_done () || !timed_out) do
    ignore (Glib.Main.iteration true)
  done;
  Glib.Timeout.remove timer;
  if !timed_out then Alcotest.fail "the main loop timed out"

let spawn_eio f = Domain.spawn (fun () -> Eio_main.run f)

let test_to_ui_keeps_order () =
  let senders = 4 and per_sender = 25_000 and capacity = 256 in
  let next = Array.make senders 0 in
  let received = ref 0 and batches = ref 0 and largest = ref 0 in
  let ui_domain = Domain.self () in
  let on_batch batch =
    Alcotest.(check bool)
      "runs in the GTK domain" true
      ((Domain.self () :> int) = (ui_domain :> int));
    incr batches;
    largest := max !largest (List.length batch);
    batch
    |> List.iter (fun (sender, number) ->
        if next.(sender) <> number then
          Alcotest.failf "sender %d: got %d, expected %d" sender number
            next.(sender);
        next.(sender) <- number + 1;
        incr received)
  in
  let queue = Bridge.To_ui.create ~capacity ~on_batch in
  let io =
    spawn_eio (fun _ ->
        List.init senders Fun.id
        |> Eio.Fiber.List.iter (fun sender ->
            for number = 0 to per_sender - 1 do
              Bridge.To_ui.send queue (sender, number)
            done))
  in
  run_loop_until (fun () -> !received = senders * per_sender);
  Domain.join io;
  Alcotest.(check bool) "respects the capacity" true (!largest <= capacity);
  Alcotest.(check bool) "sends batches" true (!batches * 2 < !received)

let test_to_ui_waits_for_space () =
  let capacity = 8 and total = 100 in
  let sent = Atomic.make 0 and received = ref [] in
  let queue =
    Bridge.To_ui.create ~capacity ~on_batch:(fun batch ->
        received := List.rev_append batch !received)
  in
  let io =
    spawn_eio (fun _ ->
        for number = 1 to total do
          Bridge.To_ui.send queue number;
          Atomic.incr sent
        done)
  in
  while Atomic.get sent < capacity do
    Unix.sleepf 0.001
  done;
  Unix.sleepf 0.05;
  Alcotest.(check int) "blocked at the capacity" capacity (Atomic.get sent);
  run_loop_until (fun () -> List.length !received = total);
  Domain.join io;
  Alcotest.(check (list int))
    "all arrive in order" (List.init total succ) (List.rev !received)

let test_to_eio_burst_from_callback () =
  let total = 50_000 in
  let queue = Bridge.To_eio.create () in
  let io =
    spawn_eio (fun _ ->
        let rec receive ~expected ~batches =
          if expected = total then batches
          else
            let batch = Bridge.To_eio.take_all queue in
            List.iteri
              (fun i number ->
                if number <> expected + i then failwith "out of order")
              batch;
            receive
              ~expected:(expected + List.length batch)
              ~batches:(batches + 1)
        in
        receive ~expected:0 ~batches:0)
  in
  let is_sent = ref false in
  let (_ : Glib.Idle.id) =
    Glib.Idle.add (fun () ->
        for number = 0 to total - 1 do
          Bridge.To_eio.send queue number
        done;
        is_sent := true;
        false)
  in
  run_loop_until (fun () -> !is_sent);
  let batches = Domain.join io in
  Alcotest.(check bool) "takes batches" true (batches * 2 < total)

let with_folder ~files f =
  let folder = Filename.temp_dir "ocgtk-eio" "" in
  let write i =
    Out_channel.with_open_bin
      (Filename.concat folder (string_of_int i))
      (fun file -> output_string file "one\ntwo\n")
  in
  List.iter write (List.init files Fun.id);
  let remove () =
    Sys.readdir folder
    |> Array.iter (fun name -> Sys.remove (Filename.concat folder name));
    Sys.rmdir folder
  in
  Fun.protect ~finally:remove (fun () -> f folder)

let start_scanner ~capacity ~on_batch =
  let events = Bridge.To_ui.create ~capacity ~on_batch in
  let commands = Bridge.To_eio.create () in
  let io =
    spawn_eio (fun env ->
        Scanner.serve ~fs:(Eio.Stdenv.fs env) ~commands ~events)
  in
  (commands, io)

let test_scanner_counts_lines () =
  with_folder ~files:200 @@ fun folder ->
  let lines = ref 0 and is_finished = ref false in
  let handle : Scanner.event -> unit = function
    | Counted counted -> lines := !lines + counted.lines
    | Finished -> is_finished := true
    | Skipped { path; reason } -> Alcotest.failf "skipped %s: %s" path reason
    | Cancelled -> Alcotest.fail "cancelled"
    | Started _ -> ()
  in
  let commands, io = start_scanner ~capacity:16 ~on_batch:(List.iter handle) in
  Bridge.To_eio.send commands (Scan folder);
  run_loop_until (fun () -> !is_finished);
  Bridge.To_eio.send commands Quit;
  Domain.join io;
  Alcotest.(check int) "lines" 400 !lines

let test_scanner_reports_missing_folder () =
  let skipped = ref 0 and is_finished = ref false in
  let handle : Scanner.event -> unit = function
    | Skipped _ -> incr skipped
    | Finished -> is_finished := true
    | Started _ | Counted _ | Cancelled -> ()
  in
  let commands, io = start_scanner ~capacity:16 ~on_batch:(List.iter handle) in
  Bridge.To_eio.send commands (Scan "/no/such/folder");
  run_loop_until (fun () -> !is_finished);
  Bridge.To_eio.send commands Quit;
  Domain.join io;
  Alcotest.(check int) "skipped" 1 !skipped

(* As when the window closes during a scan. Hangs if [Quit] can't interrupt a
   blocked [send]. *)
let test_scanner_quits_after_loop_ended () =
  with_folder ~files:50 @@ fun folder ->
  let commands, io = start_scanner ~capacity:4 ~on_batch:ignore in
  Bridge.To_eio.send commands (Scan folder);
  Unix.sleepf 0.1;
  Bridge.To_eio.send commands Quit;
  Domain.join io

let () =
  let case name test = Alcotest.test_case name `Quick test in
  Alcotest.run "eio_domains"
    [
      ( "bridge",
        [
          case "messages to GTK keep their order" test_to_ui_keeps_order;
          case "a full queue blocks the sender" test_to_ui_waits_for_space;
          case "a callback sends a burst to Eio" test_to_eio_burst_from_callback;
        ] );
      ( "scanner",
        [
          case "counts the lines of a folder" test_scanner_counts_lines;
          case "reports a missing folder" test_scanner_reports_missing_folder;
          case "quits after the main loop ended"
            test_scanner_quits_after_loop_ended;
        ] );
    ]
