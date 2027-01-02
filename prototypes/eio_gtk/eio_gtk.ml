module Embed = Eio_linux_driven.Embed
open Ocglib

type source = nativeint

external source_create : int -> Unix.file_descr -> (unit -> int) -> source
  = "eio_gtk_source_create"

external source_destroy : source -> unit = "eio_gtk_source_destroy"

type job = { sw : Eio.Switch.t; fn : unit -> unit }
type running = { jobs : job Eio.Stream.t; domain : Domain.id }

let running : running option Atomic.t = Atomic.make None

(* Lower than GTK's input events (0), the same as its drawing (120). *)
let default_priority = 120
let default_budget_ns = 2_000_000
let now_ns () = Int64.to_int (Mtime.to_uint64_ns (Mtime_clock.now ()))

(* Runs fibers for about [budget_ns]. Returns the nanoseconds until the next
   timer, 0 to be called again at once, or -1 to wait for an event. *)
let run_ready eio ~budget_ns ~on_finished =
  let stop_at = now_ns () + budget_ns in
  let rec loop () =
    match Embed.step eio with
    | `Ready -> if now_ns () < stop_at then loop () else 0
    | `Wait None -> -1
    | `Wait (Some time) ->
        Int.max 1 (Int64.to_int (Mtime.to_uint64_ns time) - now_ns ())
    | `Finished ->
        on_finished ();
        -1
  in
  loop ()

let host ~priority ~budget_ns eio =
  let is_finished = ref false in
  let on_finished () = is_finished := true in
  let run_ready () =
    if !is_finished then -1 else run_ready eio ~budget_ns ~on_finished
  in
  let source = source_create priority (Embed.fd eio) run_ready in
  Fun.protect
    ~finally:(fun () -> source_destroy source)
    (fun () ->
      while not !is_finished do
        ignore (Glib.Main.iteration true : bool)
      done)

let start_job { sw; fn } =
  try Eio.Fiber.fork ~sw fn
  with Invalid_argument reason -> Eio.traceln "Eio_gtk.fork: %s" reason

(* Callbacks can't perform effects, so this fiber starts their fibers. *)
let rec start_jobs jobs =
  start_job (Eio.Stream.take jobs);
  start_jobs jobs

let run ?(priority = default_priority) ?(budget_ns = default_budget_ns) main =
  if Option.is_some (Atomic.get running) then
    failwith "Eio_gtk.run is already running";
  let jobs = Eio.Stream.create Int.max_int in
  Atomic.set running (Some { jobs; domain = Domain.self () });
  Fun.protect
    ~finally:(fun () -> Atomic.set running None)
    (fun () ->
      Embed.run ~host:(host ~priority ~budget_ns) (fun env ->
          Eio.Fiber.first (fun () -> start_jobs jobs) (fun () -> main env)))

let fork ~sw fn =
  match Atomic.get running with
  | Some { jobs; domain } when domain = Domain.self () ->
      Eio.Switch.check sw;
      Eio.Stream.add jobs { sw; fn }
  | Some _ | None -> invalid_arg "Eio_gtk.fork: Eio_gtk.run isn't running here"
