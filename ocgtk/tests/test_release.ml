(** What happens when the collector frees the last reference to an object.

    Its signal handlers run then, which are OCaml code, so that has to wait
    until the collector is done. *)

open Alcotest
module Raw = Ocgtk.Raw

let require_gtk = Gtk_test_helpers.require_gtk
let count = 200

(* Allocates enough for a collection to start while the handler runs. *)
let allocate () =
  ignore (Sys.opaque_identity (List.init 1000 (fun i -> string_of_int i)))

let label_with_handler destroyed =
  let label = Raw.Label.new_ (Some "text") in
  ignore
    (Raw.Widget.on_destroy
       (label :> Raw.Widget.t)
       ~callback:(fun () ->
         allocate ();
         incr destroyed));
  label

let[@inline never] drop_labels destroyed =
  for _ = 1 to count do
    ignore (Sys.opaque_identity (label_with_handler destroyed))
  done

let test_release_collected () =
  let destroyed = ref 0 in
  drop_labels destroyed;
  Gc.full_major ();
  Gobject.release_collected ();
  check int "handlers" count !destroyed

let test_main_loop () =
  let destroyed = ref 0 in
  drop_labels destroyed;
  Gc.full_major ();
  while Ocgtk.Main.iteration false do
    ()
  done;
  check int "handlers" count !destroyed

let test_no_main_loop () =
  let destroyed = ref 0 in
  drop_labels destroyed;
  for _ = 1 to 5 do
    Gc.full_major ()
  done;
  check int "handlers" count !destroyed

(* The value holds the label by itself once [hold] returns. *)
let test_value () =
  let destroyed = ref 0 in
  let[@inline never] hold () =
    let gtype = Raw.Label.gtype () in
    let value = Gobject.Value.create gtype in
    Gobject.Value.set_object_exn value gtype (label_with_handler destroyed);
    value
  in
  let[@inline never] drop () =
    let value = hold () in
    Gc.full_major ();
    Gobject.release_collected ();
    check int "while the value has it" 0 !destroyed;
    ignore (Sys.opaque_identity value)
  in
  drop ();
  Gc.full_major ();
  Gobject.release_collected ();
  check int "once it is gone" 1 !destroyed

let test_dropped_by_handler () =
  let inner = ref 0 in
  let[@inline never] drop () =
    let label = Raw.Label.new_ None in
    ignore
      (Raw.Widget.on_destroy
         (label :> Raw.Widget.t)
         ~callback:(fun () ->
           ignore (Sys.opaque_identity (label_with_handler inner));
           Gc.full_major ()))
  in
  drop ();
  for _ = 1 to 3 do
    Gc.full_major ();
    Gobject.release_collected ()
  done;
  check int "inner handler" 1 !inner

(* A finalizer can run on any domain, but GTK only works on its own thread. *)
let test_other_domain () =
  let main = Domain.self () in
  let wrong_domain = Atomic.make 0 and destroyed = ref 0 in
  let labels =
    List.init count (fun _ ->
        let label = Raw.Label.new_ None in
        ignore
          (Raw.Widget.on_destroy
             (label :> Raw.Widget.t)
             ~callback:(fun () ->
               incr destroyed;
               if (Domain.self () :> int) <> (main :> int) then
                 Atomic.incr wrong_domain));
        label)
  in
  let shared = Atomic.make labels in
  Domain.join
    (Domain.spawn (fun () ->
         Atomic.set shared [];
         for _ = 1 to 3 do
           Gc.full_major ()
         done));
  Gc.full_major ();
  Gobject.release_collected ();
  check int "handlers" count !destroyed;
  check int "on another domain" 0 (Atomic.get wrong_domain)

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "Release"
    [
      ( "Signal handlers run",
        [
          case "on request" test_release_collected;
          case "in the main loop" test_main_loop;
          case "without a main loop" test_no_main_loop;
          case "for an object in a GValue" test_value;
          case "when a handler drops another object" test_dropped_by_handler;
          case "for objects another domain drops" test_other_domain;
        ] );
    ]
