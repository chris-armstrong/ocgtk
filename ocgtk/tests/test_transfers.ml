(** Tests that errors, bytes and records are freed exactly once when they pass
    between OCaml and C, whichever side owns them. *)

open Alcotest
module Raw = Ocgtk.Raw
module Task = Ocgio.Raw.Task
module Bytes_icon = Ocgio.Raw.Bytes_icon
module Proxy_resolver = Ocgio.Raw.Proxy_resolver
module Event = Ocgdk.Raw.Event
module Content_formats = Ocgdk.Raw.Content_formats
module Gl_shader = Ocgsk.Raw.Gl_shader
module Drop_target_async = Raw.Drop_target_async

external counted_error : unit -> GError.t = "ml_test_error"
external live_errors : unit -> int = "ml_test_live_errors"
external counted_bytes : string -> Glib_bytes.t = "ml_test_bytes"
external live_bytes : unit -> int = "ml_test_live_bytes"
external new_task : unit -> Task.t = "ml_test_task"
external failed_task : unit -> Task.t = "ml_test_failed_task"
external new_resolver : unit -> Proxy_resolver.t = "ml_test_resolver"
external event_without_axes : unit -> Event.t = "ml_test_event_without_axes"

external formats_references : Drop_target_async.t -> int
  = "ml_test_formats_references"

let require_gtk = Gtk_test_helpers.require_gtk

let rec iterate count =
  if count > 0 then (
    ignore (Ocgtk.Main.iteration false);
    iterate (count - 1))

let collect () =
  iterate 5;
  Gc.full_major ();
  Gobject.release_collected ();
  Gc.full_major ();
  Gobject.release_collected ()

(* ========== Errors ========== *)

(* [give error] passes [error] to an object that keeps it, and drops the
   object. *)
let test_given_error give () =
  let[@inline never] run () =
    let error = counted_error () in
    give error;
    collect ();
    check string "still readable" "counted" (GError.message error);
    check int "only OCaml's copy is left" 1 (live_errors ())
  in
  run ();
  collect ();
  check int "all freed" 0 (live_errors ())

let give_to_task error = Task.return_error (new_task ()) error

let give_to_stream error =
  Raw.Media_stream.gerror (Raw.Media_file.new_ () :> Raw.Media_stream.t) error

let test_returned_error () =
  let[@inline never] fail () =
    match Task.propagate_boolean (failed_task ()) with
    | Ok _ -> Alcotest.fail "expected an error"
    | Error error ->
        check string "message" "counted" (GError.message error);
        check int "no second copy" 1 (live_errors ())
  in
  fail ();
  collect ();
  check int "all freed" 0 (live_errors ())

(* [get_error] has no result of its own, only the error. *)
let test_print_error () =
  let get_error = Raw.Print_operation.get_error in
  let operation = Raw.Print_operation.new_ () in
  check bool "no error yet" true (Result.is_ok (get_error operation));
  Raw.Print_operation.set_n_pages operation 1;
  Raw.Print_operation.set_export_filename operation "/nonexistent/file.pdf";
  check bool "can't print" true
    (Result.is_error (Raw.Print_operation.run operation `EXPORT None));
  match get_error operation with
  | Ok () -> Alcotest.fail "expected an error"
  | Error error ->
      check bool "has a message" false (String.equal "" (GError.message error))

(* ========== Bytes ========== *)

(* [use bytes] passes [bytes] to C or gets them from C, and drops whatever else
   holds on to them. *)
let test_bytes use contents () =
  let[@inline never] run () =
    let bytes = counted_bytes contents in
    use bytes;
    collect ();
    check int "not freed while OCaml has them" 1 (live_bytes ());
    check string "contents" contents (Glib_bytes.to_string bytes)
  in
  run ();
  collect ();
  check int "all freed" 0 (live_bytes ())

let shader_source =
  "uniform float x;\n\
   void mainImage(out vec4 c, in vec2 f, in vec2 r, in vec2 u) { c = vec4(x); }"

let bounds : Ocgraphene.Raw.Rect.t =
  { origin = { x = 0.; y = 0. }; size = { width = 1.; height = 1. } }

let push_shader bytes =
  let snapshot = Raw.Snapshot.new_ () in
  let shader = Gl_shader.new_from_bytes (Glib_bytes.create shader_source) in
  Raw.Snapshot.push_gl_shader snapshot shader bounds bytes;
  Raw.Snapshot.pop snapshot

let get_from_icon bytes =
  let icon = Bytes_icon.new_ bytes in
  ignore (Sys.opaque_identity (Bytes_icon.get_bytes icon))

(* ========== Results the function did not fill in ========== *)

let test_no_axes () =
  let has_axes, axes = Event.get_axes (event_without_axes ()) in
  check bool "has axes" false has_axes;
  check int "number of axes" 0 (Array.length axes)

(* An invalid address makes the function return NULL instead of an array. *)
let test_no_array () =
  match Proxy_resolver.lookup (new_resolver ()) "not an address" None with
  | Ok _ -> Alcotest.fail "expected an error"
  | Error error ->
      check bool "has a message" false (String.equal "" (GError.message error))

(* ========== Records ========== *)

let test_drop_formats () =
  let formats = Content_formats.new_ (Some [| "text/plain" |]) in
  let target = Drop_target_async.new_ (Some formats) [ `COPY ] in
  let before = formats_references target in
  ignore (Sys.opaque_identity (Drop_target_async.get_formats target));
  collect ();
  check int "references" before (formats_references target);
  ignore (Sys.opaque_identity formats)

let () =
  let case name test = test_case name `Quick (require_gtk test) in
  run "Transfers"
    [
      ( "An error",
        [
          case "given to a task" (test_given_error give_to_task);
          case "given to a media stream" (test_given_error give_to_stream);
          case "returned by a function" test_returned_error;
          case "of a print operation" test_print_error;
        ] );
      ( "Bytes",
        [
          case "given to a snapshot" (test_bytes push_shader "\000\000\128\063");
          case "returned by an icon" (test_bytes get_from_icon "icon");
        ] );
      ( "A missing array",
        [
          case "axes of an event" test_no_axes;
          case "result of a failed call" test_no_array;
        ] );
      ("A drop target", [ case "returns its formats" test_drop_formats ]);
    ]
