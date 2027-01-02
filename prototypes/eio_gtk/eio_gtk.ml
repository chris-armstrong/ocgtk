module Driver = Eio_linux_driven.Driver
open Ocglib

type source = nativeint

external source_create : int -> (unit -> int) -> source
  = "eio_gtk_source_create"

external source_fd : source -> Unix.file_descr = "eio_gtk_source_fd"
external source_kick : source -> unit = "eio_gtk_source_kick"
external source_destroy : source -> unit = "eio_gtk_source_destroy"

type running = { driver : Driver.t; source : source; domain : Domain.id }

let running : running option Atomic.t = Atomic.make None

(* Lower than GTK's input events (0), the same as its drawing (120). *)
let default_priority = 120
let default_budget_ns = 2_000_000

let check_not_running () =
  if Option.is_some (Atomic.get running) then
    failwith "Eio_gtk.run is already running"

let run ?(priority = default_priority) ?(budget_ns = default_budget_ns) main =
  let drive driver =
    let is_finished = ref false in
    let run_ready () =
      if !is_finished then -1
      else
        match Driver.run_ready driver ~budget_ns with
        | `Again -> 0
        | `Wait None -> -1
        | `Wait (Some ns) -> Int.max 1 ns
        | `Finished ->
            is_finished := true;
            -1
    in
    let source = source_create priority run_ready in
    let state = Some { driver; source; domain = Domain.self () } in
    let stop () =
      Atomic.set running None;
      source_destroy source
    in
    Fun.protect ~finally:stop (fun () ->
        Atomic.set running state;
        Driver.set_eventfd driver (source_fd source);
        Driver.start driver;
        while not !is_finished do
          ignore (Glib.Main.iteration true : bool)
        done)
  in
  check_not_running ();
  Driver.run ~driver:drive main

let fork ~sw fn =
  match Atomic.get running with
  | Some { driver; source; domain } when domain = Domain.self () ->
      Driver.fork_root driver (fun () -> Eio.Fiber.fork ~sw fn);
      (* The fiber may have started IO or a timer. *)
      source_kick source
  | Some _ | None -> invalid_arg "Eio_gtk.fork: Eio_gtk.run isn't running here"
