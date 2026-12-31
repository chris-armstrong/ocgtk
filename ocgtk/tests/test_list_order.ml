(** Tests that a list keeps its order between C and OCaml, in both directions:
    the head of the C list is the head of the OCaml list.

    [ocglib/wrappers.h] explains how the converters do that. These tests compare
    them with C code that follows [->next] from the head, so that they show the
    order C uses, not an order that looks right. The two can differ:
    [gtk_size_group_get_widgets] gives the widget added last first. *)

open Alcotest
open Ocgtk
open List_order_stubs
module Layout = Ocpango.Raw.Layout
module Layout_line = Ocpango.Raw.Layout_line
module Attribute = Ocpango.Raw.Attribute
module Attr_list = Ocpango.Raw.Attr_list
module Attr_iterator = Ocpango.Raw.Attr_iterator
module Glyph_item = Ocpango.Raw.Glyph_item

let nativeint =
  testable (fun ppf address -> Format.fprintf ppf "%nx" address) Nativeint.equal

let addresses = list nativeint

let present label = function
  | Some value -> value
  | None -> failf "%s: expected Some, got None" label

(* ========== The converters ========== *)

let inputs =
  [ ("", []); ("a", [ "a" ]); ("ab", [ "a"; "b" ]); ("abc", [ "a"; "b"; "c" ]) ]

let test_to_ml convert () =
  List.iter
    (fun (letters, expected) ->
      check (list string) letters expected (convert letters))
    inputs;
  let long = String.init 10_000 (fun i -> Char.chr (97 + (i mod 26))) in
  (* A minor heap too small for the list, so that the GC moves the cells while
     the converter still holds them *)
  let gc = Gc.get () in
  Gc.set { gc with minor_heap_size = 4096 };
  let result = convert long in
  Gc.set gc;
  check bool "long list" true (String.concat "" result = long)

let test_of_ml convert () =
  List.iter
    (fun (expected, letters) ->
      check string expected expected (convert letters))
    inputs

(* ========== Generated functions, lists of objects ========== *)

(* [count] guards against a list too short to have an order. *)
let check_same_order ~count c_order objects =
  check int "elements" count (Array.length c_order);
  check addresses "same order as C" (Array.to_list c_order)
    (List.map address objects)

let label text = Raw.Label.new_ (Some text)

let test_size_group () =
  let group = Raw.Size_group.new_ `BOTH in
  let labels = List.map label [ "a"; "b"; "c" ] in
  List.iter
    (fun l -> Raw.Size_group.add_widget group (l :> Raw.Widget.t))
    labels;
  check_same_order ~count:3
    (c_size_group_widgets group)
    (Raw.Size_group.get_widgets group)

let test_layer2 () =
  let group = Size_group.new_ `BOTH in
  List.iter
    (fun text -> group#add_widget (Label.new_ (Some text) :> Widget.widget_t))
    [ "a"; "b"; "c" ];
  check addresses "same order as layer 1"
    (List.map address (Raw.Size_group.get_widgets group#as_size_group))
    (List.map
       (fun (widget : Widget.widget_t) -> address widget#as_widget)
       (group#get_widgets ()))

let tagged_buffer () =
  let buffer = Raw.Text_buffer.new_ None in
  Raw.Text_buffer.set_text buffer "text";
  let table = Raw.Text_buffer.get_tag_table buffer in
  List.iter
    (fun name ->
      let tag = Raw.Text_tag.new_ (Some name) in
      ignore (Raw.Text_tag_table.add table tag);
      let start, end_ = Raw.Text_buffer.get_bounds buffer in
      Raw.Text_buffer.apply_tag buffer tag start end_)
    [ "low"; "middle"; "high" ];
  buffer

let test_tags () =
  let buffer = tagged_buffer () in
  let iter = Raw.Text_buffer.get_iter_at_offset buffer 1 in
  let tags = Raw.Text_iter.get_tags iter in
  check_same_order ~count:3 (c_tags iter) tags;
  check (list string) "ascending priority, as GTK documents"
    [ "low"; "middle"; "high" ]
    (List.map Raw.Text_tag.get_name tags)

let test_toggled_tags () =
  let iter = Raw.Text_buffer.get_start_iter (tagged_buffer ()) in
  check_same_order ~count:3 (c_toggled_tags iter)
    (Raw.Text_iter.get_toggled_tags iter true)

let test_marks () =
  let buffer = Raw.Text_buffer.new_ None in
  Raw.Text_buffer.set_text buffer "text";
  let iter = Raw.Text_buffer.get_iter_at_offset buffer 2 in
  List.iter
    (fun name ->
      ignore (Raw.Text_buffer.create_mark buffer (Some name) iter true))
    [ "a"; "b"; "c" ];
  let iter = Raw.Text_buffer.get_iter_at_offset buffer 2 in
  check_same_order ~count:3 (c_marks iter) (Raw.Text_iter.get_marks iter)

let test_builder_objects () =
  let builder =
    Raw.Builder.new_from_string
      {|<interface>
          <object class="GtkLabel" id="a"/>
          <object class="GtkLabel" id="b"/>
          <object class="GtkLabel" id="c"/>
        </interface>|}
  in
  check_same_order ~count:3
    (c_builder_objects builder)
    (Raw.Builder.get_objects builder)

let test_tree_view_columns () =
  let view = Raw.Tree_view.new_ () in
  List.iter
    (fun title ->
      let column = Raw.Tree_view_column.new_ () in
      Raw.Tree_view_column.set_title column title;
      ignore (Raw.Tree_view.append_column view column))
    [ "a"; "b"; "c" ];
  check (list string) "from left to right" [ "a"; "b"; "c" ]
    (List.map Raw.Tree_view_column.get_title (Raw.Tree_view.get_columns view))

(* ========== Lists of interfaces, in both directions ========== *)

let test_files () =
  let paths = [ "/a"; "/b"; "/c" ] in
  let files = List.map file_for_path paths in
  let result = Ocgdk.Raw.File_list.(get_files (new_from_list files)) in
  check
    (list (option string))
    "paths"
    (List.map Option.some paths)
    (List.map Ocgio.Raw.File.get_path result);
  (* An array goes in without a list converter, so an error in one direction
     can't make up for an error in the other. *)
  let result =
    Ocgdk.Raw.File_list.(get_files (new_from_array (Array.of_list files)))
  in
  check
    (list (option string))
    "paths, from an array"
    (List.map Option.some paths)
    (List.map Ocgio.Raw.File.get_path result)

let test_accessibles () =
  let labels = List.map label [ "a"; "b"; "c" ] in
  let list =
    Raw.Accessible_list.new_from_list
      (List.map Raw.Accessible.from_gobject labels)
  in
  let expected = List.map address labels in
  check addresses "what C received" expected
    (Array.to_list (c_accessibles list));
  check addresses "back in OCaml" expected
    (List.map address (Raw.Accessible_list.get_objects list))

(* ========== Lists of records ========== *)

let layout_of markup =
  let layout =
    Raw.Widget.create_pango_layout (label "" :> Raw.Widget.t) (Some "")
  in
  Layout.set_markup layout markup;
  layout

let attributes_of markup =
  present "attributes" (Layout.get_attributes (layout_of markup))

let test_layout_lines () =
  let layout = layout_of "a\nbb\nccc" in
  let starts lines = List.map Layout_line.get_length lines in
  check (list int) "first line first" [ 1; 2; 3 ]
    (starts (Layout.get_lines layout));
  check (list int) "read only" [ 1; 2; 3 ]
    (starts (Layout.get_lines_readonly layout))

let test_attributes () =
  check (list int) "by start" [ 0; 1; 2 ]
    (Attr_list.get_attributes (attributes_of "<b>a</b><i>b</i><u>c</u>")
    |> List.map attribute_start)

let test_iterator_attributes () =
  let attributes = attributes_of "<b><i><s>a</s></i></b>" in
  let c_order = Array.to_list (c_first_attribute_types attributes) in
  check int "elements" 3 (List.length c_order);
  check (list int) "same order as C" c_order
    (Attr_iterator.get_attrs (Attr_list.get_iterator attributes)
    |> List.map attribute_type)

let test_glyph_items () =
  let item = first_glyph_item (layout_of "abc") in
  let colours =
    attributes_of
      {|<span color="red">a</span><span color="lime">b</span><span color="blue">c</span>|}
  in
  check (list int) "in text order" [ 0; 1; 2 ]
    (Glyph_item.apply_attrs item "abc" colours |> List.map glyph_item_offset)

let test_tree_paths () =
  let store = Raw.List_store.newv [| Gobject.Type.int_ |] in
  for _ = 1 to 3 do
    ignore (Raw.List_store.append store)
  done;
  let view = Raw.Icon_view.new_with_model (Raw.Tree_model.from_gobject store) in
  Raw.Icon_view.set_selection_mode view `MULTIPLE;
  Raw.Icon_view.select_all view;
  let c_order = Array.to_list (c_selected_items view) in
  check int "elements" 3 (List.length c_order);
  check (list int) "same order as C" c_order
    (Raw.Icon_view.get_selected_items view
    |> List.map (fun path ->
        (present "indices" (Raw.Tree_path.get_indices_with_depth path)).(0)))

let () =
  let case name f = test_case name `Quick (Gtk_test_helpers.require_gtk f) in
  run "List order"
    [
      ( "converters, C to OCaml",
        [
          test_case "Val_GList_with" `Quick (test_to_ml glist_macro_to_ml);
          test_case "Val_GSList_with" `Quick (test_to_ml gslist_macro_to_ml);
          test_case "Val_GList" `Quick (test_to_ml glist_function_to_ml);
          test_case "Val_GSList" `Quick (test_to_ml gslist_function_to_ml);
        ] );
      ( "converters, OCaml to C",
        [
          test_case "GList_val_with" `Quick (test_of_ml glist_macro_of_ml);
          test_case "GSList_val_with" `Quick (test_of_ml gslist_macro_of_ml);
          test_case "GList_val" `Quick (test_of_ml glist_function_of_ml);
          test_case "GSList_val" `Quick (test_of_ml gslist_function_of_ml);
        ] );
      ( "GSList functions",
        [
          case "SizeGroup.get_widgets" test_size_group;
          case "layer 2" test_layer2;
          case "TextIter.get_tags" test_tags;
          case "TextIter.get_toggled_tags" test_toggled_tags;
          case "TextIter.get_marks" test_marks;
          case "Builder.get_objects" test_builder_objects;
          case "FileList, both directions" test_files;
          case "Layout.get_lines" test_layout_lines;
          case "AttrList.get_attributes" test_attributes;
          case "AttrIterator.get_attrs" test_iterator_attributes;
          case "GlyphItem.apply_attrs" test_glyph_items;
        ] );
      ( "GList functions",
        [
          case "TreeView.get_columns" test_tree_view_columns;
          test_case "AccessibleList, both directions" `Quick
            (Gtk_test_helpers.require_gtk
               (Gtk_test_helpers.require_gtk_version 4 14 0 test_accessibles));
          case "IconView.get_selected_items" test_tree_paths;
        ] );
    ]
