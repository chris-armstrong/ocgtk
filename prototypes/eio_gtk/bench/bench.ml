(* Compares Eio in GTK's loop with Eio's own loop, and measures how fibers and
   drawing share the time. Run one case: bench.exe <loop> <case>, where <loop> is
   "eio" or the GLib priority of the fibers. *)

open Ocgtk
open Eio.Std

let now = Unix.gettimeofday

(* -- Cases that don't need GTK -- *)

let per_op name n seconds =
  Printf.printf "%-12s %8.2f us\n%!" name (seconds *. 1e6 /. float_of_int n)

let time name n fn =
  let started = now () in
  fn n;
  per_op name n (now () -. started)

let yield _ =
  time "yield" 1_000_000 (fun n ->
      for _ = 1 to n do
        Fiber.yield ()
      done)

let ping_pong n =
  Switch.run @@ fun sw ->
  let a, b = Eio_unix.Net.socketpair_stream ~sw () in
  let side first flow () =
    let buf = Cstruct.create 1 in
    for _ = 1 to n do
      if first then Eio.Flow.write flow [ buf ];
      Eio.Flow.read_exact flow buf;
      if not first then Eio.Flow.write flow [ buf ]
    done
  in
  Fiber.both (side true a) (side false b)

let round_trip _ = time "round trip" 50_000 ping_pong

let throughput _ =
  Switch.run @@ fun sw ->
  let a, b = Eio_unix.Net.socketpair_stream ~sw () in
  let chunk = Cstruct.create 65536 and chunks = 20_000 in
  let started = now () in
  Fiber.both
    (fun () ->
      for _ = 1 to chunks do
        Eio.Flow.write a [ chunk ]
      done;
      Eio.Flow.close a)
    (fun () ->
      let buf = Cstruct.create 65536 in
      try
        while true do
          ignore (Eio.Flow.single_read b buf : int)
        done
      with End_of_file -> ());
  let bytes = float_of_int (chunks * 65536) in
  Printf.printf "%-12s %8.2f GB/s\n%!" "throughput"
    (bytes /. 1e9 /. (now () -. started))

let timer env =
  List.iter
    (fun s ->
      let n = 200 in
      let late = ref 0. in
      for _ = 1 to n do
        let started = now () in
        Eio.Time.sleep env#clock s;
        late := !late +. (now () -. started -. s)
      done;
      per_op (Printf.sprintf "late %.1fms" (s *. 1e3)) n !late)
    [ 0.0001; 0.0015; 0.005 ]

let other_domain _ =
  (* The other domain spins, so this is the time to wake this one and return. *)
  let request = Atomic.make None and is_done = Atomic.make false in
  let rec serve () =
    match Atomic.exchange request None with
    | Some resolver ->
        Promise.resolve resolver ();
        serve ()
    | None ->
        if not (Atomic.get is_done) then (
          Domain.cpu_relax ();
          serve ())
  in
  let domain = Domain.spawn serve in
  time "other domain" 20_000 (fun n ->
      for _ = 1 to n do
        let promise, resolver = Promise.create () in
        Atomic.set request (Some resolver);
        Promise.await promise
      done);
  Atomic.set is_done true;
  Domain.join domain

(* -- Cases with a window -- *)

let spin_for s =
  let until = now () +. s in
  while now () < until do
    ()
  done

let with_window fn =
  ignore (Main.init () : string array);
  let window = Window.new_ () in
  let label = Label.new_ (Some "0") in
  window#set_child (Some (label :> Widget.widget_t));
  window#present ();
  fn window label

let switches () =
  In_channel.with_open_text "/proc/self/status" In_channel.input_all
  |> String.split_on_char '\n'
  |> List.filter_map (fun l ->
      Scanf.sscanf_opt l "voluntary_ctxt_switches: %d" Fun.id)
  |> List.fold_left ( + ) 0

let idle env =
  with_window @@ fun _ _ ->
  Eio.Time.sleep env#clock 1.;
  let cpu = Sys.time () and before = switches () in
  Eio.Time.sleep env#clock 3.;
  Printf.printf "%-12s %8.2f ms CPU/s, %.1f wakeups/s\n%!" "idle"
    ((Sys.time () -. cpu) *. 1e3 /. 3.)
    (float_of_int (switches () - before) /. 3.)

(* Frames drawn, and work done by fibers, in two seconds. *)
let share ~draw_ms work env =
  with_window @@ fun window label ->
  Eio.Time.sleep env#clock 0.3;
  let frames = ref 0 and worst = ref 0. and last = ref (now ()) in
  let on_frame () =
    let t = now () in
    worst := Float.max !worst (t -. !last);
    last := t;
    incr frames;
    label#set_text (string_of_int !frames);
    spin_for (draw_ms /. 1e3)
  in
  let clock =
    match window#get_frame_clock () with
    | Some clock -> clock
    | None -> failwith "the window has no frame clock"
  in
  ignore (clock#on_update ~callback:on_frame ());
  clock#begin_updating ();
  let work_done = ref 0 in
  let busy () =
    while true do
      work ();
      incr work_done
    done
  in
  Fiber.first busy (fun () -> Eio.Time.sleep env#clock 2.);
  Printf.printf
    "draw %2.0f ms: %5.1f frames/s, worst gap %6.1f ms, %7d work/s\n%!" draw_ms
    (float_of_int !frames /. 2.)
    (!worst *. 1e3) (!work_done / 2)

let io () = ping_pong 10

let cases =
  [
    ("yield", yield);
    ("round-trip", round_trip);
    ("throughput", throughput);
    ("timer", timer);
    ("other-domain", other_domain);
    ("idle", idle);
    ("cpu-light", share ~draw_ms:1. Fiber.yield);
    ("cpu-heavy", share ~draw_ms:30. Fiber.yield);
    ("io-light", share ~draw_ms:1. io);
    ("io-heavy", share ~draw_ms:30. io);
  ]

let () =
  match Sys.argv with
  | [| _; loop; case |] -> (
      let main = List.assoc case cases in
      match int_of_string_opt loop with
      | None -> Eio_linux_driven.run main
      | Some priority -> Eio_gtk.run ~priority main)
  | _ -> prerr_endline "usage: bench.exe <eio|priority> <case>"
