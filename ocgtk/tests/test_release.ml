(** Tests that signal handlers run safely when an object is garbage collected.

    When an OCaml value owns the last reference to an object, collecting the
    value frees the object, which runs handlers such as [on_destroy]. OCaml code
    can't run during a collection, so the object has to be freed afterwards. *)

open Alcotest
module Raw = Ocgtk.Raw

let require_gtk = Gtk_test_helpers.require_gtk
let count = 200

(* Allocates enough memory to start a garbage collection. Handlers call
   this, so that the tests cover a collection that starts while a handler runs. *)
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

(* Runs [callback] in a main loop until it returns [false]. The loop always has
   something to do, because the timeout is due again at once. *)
let run_busy_loop callback =
  let (_ : Glib.Timeout.id) =
    Glib.Timeout.add ~ms:0
      ~callback:(fun () ->
        let continue = callback () in
        if not continue then Ocgtk.Main.quit ();
        continue)
      ()
  in
  Ocgtk.Main.main ()

let test_busy_main_loop () =
  let destroyed = ref 0 in
  let rounds = ref 0 in
  run_busy_loop (fun () ->
      if Int.equal !rounds 0 then begin
        drop_labels destroyed;
        Gc.full_major ()
      end;
      incr rounds;
      !rounds < 100 && !destroyed < count);
  check int "handlers" count !destroyed

let test_not_during_callback () =
  let destroyed = ref 0 in
  let during_callback = ref 0 in
  let rounds = ref 0 in
  run_busy_loop (fun () ->
      incr rounds;
      let before = !destroyed in
      drop_labels destroyed;
      Gc.full_major ();
      Gc.full_major ();
      during_callback := !during_callback + !destroyed - before;
      !rounds < 5);
  check int "during a callback" 0 !during_callback;
  check bool "between callbacks" true (!destroyed > 0)

(* After [hold] returns, only the GValue has a reference to the label. *)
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
    check int "while the GValue references it" 0 !destroyed;
    ignore (Sys.opaque_identity value)
  in
  drop ();
  Gc.full_major ();
  Gobject.release_collected ();
  check int "after the GValue is collected" 1 !destroyed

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

(* GTK only works on one thread, but a finalizer can run on any domain, even one
   that never uses GTK. The worker domains here only allocate strings, which makes
   them take part in garbage collection. Every handler must still run on the main
   domain. *)
let test_other_domains () =
  let count = 5000 in
  let main = (Domain.self () :> int) in
  let stop = Atomic.make false in
  let destroyed = Atomic.make 0 and misplaced = Atomic.make 0 in
  let work () =
    while not (Atomic.get stop) do
      allocate ()
    done
  in
  let workers = List.init 2 (fun _ -> Domain.spawn work) in
  Fun.protect
    ~finally:(fun () ->
      Atomic.set stop true;
      List.iter Domain.join workers)
    (fun () ->
      for _ = 1 to count do
        let label = Raw.Label.new_ None in
        ignore
          (Raw.Widget.on_destroy
             (label :> Raw.Widget.t)
             ~callback:(fun () ->
               Atomic.incr destroyed;
               if not (Int.equal (Domain.self () :> int) main) then
                 Atomic.incr misplaced))
      done);
  Gc.full_major ();
  Gobject.release_collected ();
  check int "handlers" count (Atomic.get destroyed);
  check int "on another domain" 0 (Atomic.get misplaced)

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "Release"
    [
      ( "Signal handlers run",
        [
          case "on request" test_release_collected;
          case "in the main loop" test_main_loop;
          case "in a busy main loop" test_busy_main_loop;
          case "but not during another callback" test_not_during_callback;
          case "without a main loop" test_no_main_loop;
          case "for an object in a GValue" test_value;
          case "when a handler makes another object unreachable"
            test_dropped_by_handler;
          case "on the main thread with other domains" test_other_domains;
        ] );
    ]
