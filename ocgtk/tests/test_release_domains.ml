(** Tests that widgets are freed on GTK's thread when GTK doesn't run on the
    domain that the program started on.

    This is a separate program because GTK can only be initialised on one
    thread. The first domain only allocates strings, which makes it take part in
    garbage collection. *)

open Alcotest
module Raw = Ocgtk.Raw

type outcome = { destroyed : int; misplaced : int }

let count = 5000

let allocate () =
  ignore (Sys.opaque_identity (List.init 1000 (fun i -> string_of_int i)))

(* Creates widgets that become unreachable at once, and counts the [on_destroy]
   handlers that run, and those that run on another domain than this one. *)
let drop_widgets ~after_each =
  let gtk_domain = (Domain.self () :> int) in
  let destroyed = Atomic.make 0 and misplaced = Atomic.make 0 in
  for _ = 1 to count do
    let label = Raw.Label.new_ None in
    ignore
      (Raw.Widget.on_destroy
         (label :> Raw.Widget.t)
         ~callback:(fun () ->
           Atomic.incr destroyed;
           if not (Int.equal (Domain.self () :> int) gtk_domain) then
             Atomic.incr misplaced));
    allocate ();
    after_each ()
  done;
  for _ = 1 to 5 do
    Gc.full_major ();
    after_each ()
  done;
  { destroyed = Atomic.get destroyed; misplaced = Atomic.get misplaced }

let use_gtk () =
  match Ocgtk.Main.init () with
  | (_ : string array) ->
      let without_loop = drop_widgets ~after_each:ignore in
      let with_iterations =
        drop_widgets ~after_each:(fun () ->
            ignore (Ocgtk.Main.iteration false : bool))
      in
      Some (without_loop, with_iterations)
  | exception Ocgtk.Main.Error _ -> None

let outcomes =
  let finished = Atomic.make false in
  let gtk =
    Domain.spawn (fun () ->
        Fun.protect ~finally:(fun () -> Atomic.set finished true) use_gtk)
  in
  while not (Atomic.get finished) do
    allocate ()
  done;
  Domain.join gtk

let check_outcome select () =
  match outcomes with
  | None -> skip ()
  | Some outcomes ->
      let { destroyed; misplaced } = select outcomes in
      check int "on another domain" 0 misplaced;
      check int "handlers" count destroyed

let () =
  run "Release with GTK on the second domain"
    [
      ( "Signal handlers run on GTK's domain",
        [
          test_case "without a main loop" `Quick (check_outcome fst);
          test_case "with main loop iterations" `Quick (check_outcome snd);
        ] );
    ]
