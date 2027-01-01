(** Tests that objects are freed when nothing uses them any more, and not
    before.

    An OCaml value owns one reference to its object, and releases it when the
    value is garbage collected. A C function that takes ownership of an argument
    needs a second reference, so that both sides can release their own. *)

open Alcotest
module Raw = Ocgtk.Raw
module Text_buffer = Raw.Text_buffer
module Text_iter = Raw.Text_iter
module Text_view = Raw.Text_view
module List_model = Ocgio.Raw.List_model
module Memory_texture = Ocgdk.Raw.Memory_texture
module Render_node = Ocgsk.Raw.Render_node

let require_gtk = Gtk_test_helpers.require_gtk
let present = Gtk_test_helpers.present
let references = Gobject.get_ref_count

let collect () =
  Gc.full_major ();
  Gobject.release_collected ();
  Gc.full_major ();
  Gobject.release_collected ()

(* Runs a collection, then allocates objects that are likely to reuse any memory
   it freed. Reading a freed object then gives wrong results instead of its old
   contents. *)
let collect_and_reuse make =
  collect ();
  ignore (Sys.opaque_identity (List.init 50 (fun _ -> make ())))

(* ========== Constructors ========== *)

let new_buffer text =
  let buffer = Text_buffer.new_ None in
  Text_buffer.set_text buffer text;
  buffer

let test_new_objects () =
  let one name count = check int name 1 count in
  one "Text_buffer" (references (Text_buffer.new_ None));
  one "String_list" (references (Raw.String_list.new_ (Some [| "a" |])));
  one "Gesture_click" (references (Raw.Gesture_click.new_ ()));
  one "Label" (references (Raw.Label.new_ None))

(* ========== Arguments that C takes ownership of ========== *)

(* [use argument] passes [argument] to a C object that takes ownership of it, and
   returns the C object. [argument] must then have two references: one owned by
   the OCaml value and one owned by the C object. *)
let check_consumed ~argument ~use =
  let owner = use argument in
  collect ();
  check int "while C owns a reference" 2 (references argument);
  ignore (Sys.opaque_identity owner)

let check_released argument =
  collect ();
  check int "after C has released its reference" 1 (references argument)

let test_constructor_argument () =
  let strings = Raw.String_list.new_ (Some [| "a"; "b" |]) in
  let[@inline never] select () =
    check_consumed ~argument:strings ~use:(fun strings ->
        Raw.Single_selection.new_ (Some (List_model.from_gobject strings)))
  in
  select ();
  check_released strings

let test_method_argument () =
  let filter = Raw.Any_filter.new_ () in
  let[@inline never] append () =
    check_consumed ~argument:filter ~use:(fun filter ->
        let every = Raw.Every_filter.new_ () in
        Raw.Multi_filter.append
          (every :> Raw.Multi_filter.t)
          (filter :> Raw.Filter.t);
        every)
  in
  append ();
  check_released filter

let test_controller () =
  let click = Raw.Gesture_click.new_ () in
  let[@inline never] add () =
    check_consumed ~argument:click ~use:(fun click ->
        let label = Raw.Label.new_ None in
        Raw.Widget.add_controller
          (label :> Raw.Widget.t)
          (click :> Raw.Event_controller.t);
        label)
  in
  add ();
  check_released click

let new_provider () =
  Ocgdk.Raw.Content_provider.new_for_bytes "text/plain"
    (Glib_bytes.create "text")

let test_array_argument () =
  let provider = new_provider () in
  let[@inline never] join () =
    check_consumed ~argument:provider ~use:(fun provider ->
        Ocgdk.Raw.Content_provider.new_union
          (Some [| provider; new_provider () |]))
  in
  join ();
  check_released provider

let test_argument_only_c_has () =
  let[@inline never] shortcut () =
    let trigger = Raw.Keyval_trigger.new_ 97 [ `CONTROL_MASK ] in
    Raw.Shortcut.new_ (Some (trigger :> Raw.Shortcut_trigger.t)) None
  in
  let shortcut = shortcut () in
  collect_and_reuse (fun () -> Raw.Keyval_trigger.new_ 98 []);
  check string "trigger" "<Control>a"
    (Raw.Shortcut.get_trigger shortcut
    |> present "trigger" |> Raw.Shortcut_trigger.to_string)

(* ========== Objects with the C type gpointer ========== *)

let test_untyped_object () =
  let model strings =
    Raw.Single_selection.new_
      (Some (List_model.from_gobject (Raw.String_list.new_ (Some strings))))
  in
  let selected strings =
    Raw.Single_selection.get_selected_item (model strings)
  in
  check bool "no item" true (Option.is_none (selected [||]));
  let item = selected [| "a" |] |> present "item" in
  collect ();
  check int "references" 1 (references item);
  check string "type" "GtkStringObject"
    (Gobject.Type.name (Gobject.get_type item))

(* ========== Classes that do not inherit from GObject ========== *)

let expression_of tag =
  let value = Gobject.Value.create (Raw.Text_tag.gtype ()) in
  Gobject.Value.set_object_exn value (Raw.Text_tag.gtype ()) tag;
  (Raw.Constant_expression.new_for_value value :> Raw.Expression.t)

let tag_name_expression tag =
  Raw.Property_expression.new_ (Raw.Text_tag.gtype ())
    (Some (expression_of tag))
    "name"

let name_of expression =
  let value = Gobject.Value.create_empty () in
  check bool "evaluates" true
    (Raw.Expression.evaluate (expression :> Raw.Expression.t) None value);
  Gobject.Value.get_string value

let test_expression () =
  let tag = Raw.Text_tag.new_ (Some "bold") in
  let[@inline never] evaluate () =
    let expression = tag_name_expression tag in
    collect_and_reuse (fun () ->
        tag_name_expression (Raw.Text_tag.new_ (Some "other")));
    check string "name" "bold" (name_of expression);
    let inner =
      Raw.Property_expression.get_expression expression |> present "inner"
    in
    Raw.Expression.unref inner;
    collect ();
    check string "after unref" "bold" (name_of expression)
  in
  evaluate ();
  check_released tag

let bounds : Ocgraphene.Raw.Rect.t =
  { origin = { x = 0.; y = 0. }; size = { width = 1.; height = 1. } }

let test_render_node () =
  let texture =
    Memory_texture.new_ 1 1 `R8G8B8A8 (Glib_bytes.create "rgba")
      (Gsize.of_int 4)
  in
  let texture_node () =
    (Ocgsk.Raw.Texture_node.new_ (texture :> Ocgdk.Raw.Texture.t) bounds
      :> Render_node.t)
  in
  let[@inline never] nest () =
    let nested = Ocgsk.Raw.Opacity_node.new_ (texture_node ()) 0.5 in
    collect ();
    check int "while a render node owns a reference" 2 (references texture);
    let child = Ocgsk.Raw.Opacity_node.get_child nested in
    check bool "child" true
      (match Render_node.get_node_type child with
      | `TEXTURE_NODE -> true
      | _ -> false)
  in
  nest ();
  check_released texture

(* ========== Text iterators ========== *)

let text = "some text\nand more"
let reuse () = collect_and_reuse (fun () -> new_buffer "other")

(* Each function below returns an iterator at offset 10, which is the start of the
   second line. Only the iterator keeps the buffer alive. *)

let[@inline never] of_buffer () =
  Text_buffer.get_iter_at_offset (new_buffer text) 10

let[@inline never] of_view () =
  let view = Text_view.new_ () in
  let buffer = Text_view.get_buffer view in
  Text_buffer.set_text buffer text;
  Text_buffer.get_iter_at_offset buffer 10

let[@inline never] of_search () =
  let start = Text_buffer.get_start_iter (new_buffer text) in
  let found, iter, _ = Text_iter.forward_search start "and" [] None in
  check bool "found" true found;
  iter

let[@inline never] of_assign () =
  let iter = Text_buffer.get_start_iter (new_buffer "other") in
  Text_iter.assign iter (of_buffer ());
  iter

let test_iterator make () =
  let iters = List.init 20 (fun _ -> make ()) in
  reuse ();
  List.iter
    (fun iter ->
      check int "offset" 10 (Text_iter.get_offset iter);
      check int "line" 1 (Text_iter.get_line iter);
      check bool "moves" true (Text_iter.forward_chars iter 3);
      let last = Text_buffer.get_end_iter (Text_iter.get_buffer iter) in
      check string "text" " more" (Text_iter.get_text iter last))
    iters

let test_failed_search () =
  let start = Text_buffer.get_start_iter (new_buffer text) in
  let found, _, _ = Text_iter.forward_search start "missing" [] None in
  check bool "found" false found

let test_iterator_releases_buffer () =
  let buffer = new_buffer text in
  let[@inline never] iterate () =
    let iter = Text_buffer.get_start_iter buffer in
    Text_iter.assign iter (Text_buffer.get_end_iter buffer);
    collect ();
    check int "while an iterator is left" 2 (references buffer);
    ignore (Sys.opaque_identity iter)
  in
  iterate ();
  check_released buffer

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "Object ownership"
    [
      ("Constructors", [ case "one reference" test_new_objects ]);
      ( "Arguments that C takes ownership of",
        [
          case "of a constructor" test_constructor_argument;
          case "of a method" test_method_argument;
          case "event controller" test_controller;
          case "in an array" test_array_argument;
          case "that only C still references" test_argument_only_c_has;
        ] );
      ( "Objects with the C type gpointer",
        [ case "nullable" test_untyped_object ] );
      ( "Classes that do not inherit from GObject",
        [
          case "expression" test_expression; case "render node" test_render_node;
        ] );
      ( "Text_iter stays valid after collecting",
        [
          case "its buffer" (test_iterator of_buffer);
          case "its view" (test_iterator of_view);
          case "the buffer it was found in" (test_iterator of_search);
          case "the iterator it was assigned" (test_iterator of_assign);
        ] );
      ( "Text_iter",
        [
          case "failed search" test_failed_search;
          case "releases its buffer" test_iterator_releases_buffer;
        ] );
    ]
