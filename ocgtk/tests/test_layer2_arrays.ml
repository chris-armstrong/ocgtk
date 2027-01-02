(** Runtime tests for arrays of objects in the main library: class methods and
    constructors take and return them as arrays of layer 2 objects. *)

open Alcotest
open Ocgtk

let require_gtk = Gtk_test_helpers.require_gtk

let test_method_returns_objects () =
  let buffer = Text_buffer.new_ None in
  let view = Text_view.new_with_buffer buffer in
  let iter = Raw.Text_buffer.get_iter_at_offset buffer#as_text_buffer 0 in
  let anchor = buffer#create_child_anchor iter in
  let label = Label.new_ (Some "anchored") in
  check int "no widgets yet" 0 (Array.length (anchor#get_widgets ()));
  view#add_child_at_anchor (label :> Widget.widget_t) anchor;
  match anchor#get_widgets () with
  | [| widget |] ->
      check bool "the widget that was added" true
        (Gobject.same label#as_widget widget#as_widget);
      widget#set_name "found";
      check string "usable as an object" "found" (label#get_name ())
  | widgets -> failf "expected one widget, got %d" (Array.length widgets)

let color_node width =
  let color = Ocgdk.Rgb_a.make ~red:1. ~green:0. ~blue:0. ~alpha:1. in
  let bounds =
    Ocgraphene.Rect.make
      ~origin:(Ocgraphene.Point.make ~x:0. ~y:0.)
      ~size:(Ocgraphene.Size.make ~width ~height:1.)
  in
  let node = Ocgsk.Color_node.new_ color bounds in
  new Ocgsk.Render_node.render_node
    (node#as_color_node :> Ocgsk.Raw.Render_node.t)

let test_constructor_takes_objects () =
  let children = [| color_node 1.; color_node 2. |] in
  let container = Ocgsk.Container_node.new_ children in
  check int "children" 2 (container#get_n_children ());
  Array.iteri
    (fun i child ->
      check bool
        (Printf.sprintf "child %d" i)
        true
        (Gobject.same child#as_render_node
           (container#get_child i)#as_render_node))
    children

let test_constructor_takes_optional_array () =
  let provider mime_type =
    Ocgdk.Content_provider.new_for_bytes mime_type (Glib_bytes.create "data")
  in
  let has_type union mime_type =
    Ocgdk.Content_formats.contain_mime_type (union#ref_formats ()) mime_type
  in
  let union =
    Ocgdk.Content_provider.new_union
      (Some [| provider "text/plain"; provider "text/html" |])
  in
  check (list bool) "offers the formats of both" [ true; true; false ]
    (List.map (has_type union) [ "text/plain"; "text/html"; "image/png" ]);
  check bool "None makes an empty provider" false
    (has_type (Ocgdk.Content_provider.new_union None) "text/plain")

let () =
  run "Layer 2 arrays"
    [
      ( "objects",
        [
          test_case "a method returns objects" `Quick
            (require_gtk test_method_returns_objects);
          test_case "a constructor takes objects" `Quick
            (require_gtk test_constructor_takes_objects);
          test_case "a constructor takes an optional array" `Quick
            (require_gtk test_constructor_takes_optional_array);
        ] );
    ]
