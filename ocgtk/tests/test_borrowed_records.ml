(** Records that point into the value they came from.

    C leaves it to the caller to keep that value alive and unchanged. OCaml code
    can't, because the collector decides when it goes, so each test drops or
    changes the value and then uses the record. *)

open Alcotest
module Attribute = Ocpango.Raw.Attribute
module Attr_iterator = Ocpango.Raw.Attr_iterator
module Attr_list = Ocpango.Raw.Attr_list
module Layout = Ocpango.Raw.Layout
module Layout_iter = Ocpango.Raw.Layout_iter
module Layout_line = Ocpango.Raw.Layout_line
module Script_iter = Ocpango.Raw.Script_iter

let require_gtk = Gtk_test_helpers.require_gtk
let present = Gtk_test_helpers.present
let layout_of = Gtk_test_helpers.layout_of

(* Collects what is unreachable, then reuses the memory it had. *)
let collect_and_reuse make =
  Gc.full_major ();
  Gc.full_major ();
  let replacements = List.init 50 (fun _ -> make ()) in
  ignore (Sys.opaque_identity replacements)

(* ========== Attribute iterators ========== *)

let markup = "<b>bold</b><i>italic</i><u>underlined</u>"

let attributes_of markup =
  Layout.get_attributes (layout_of markup) |> present "attributes"

let ranges iterator =
  let rec collect ranges =
    let range = Attr_iterator.range iterator in
    let attributes = List.length (Attr_iterator.get_attrs iterator) in
    let ranges = (range, attributes) :: ranges in
    if Attr_iterator.next iterator then collect ranges else List.rev ranges
  in
  collect []

let check_ranges label iterator =
  check
    (list (pair (pair int int) int))
    label
    [
      ((0, 4), 1);
      ((4, 10), 1);
      ((10, 20), 1);
      ((20, Int32.to_int Int32.max_int), 0);
    ]
    (ranges iterator)

let[@inline never] orphan_iterator () =
  Attr_list.get_iterator (attributes_of markup)

let test_attr_iterator_outlives_list () =
  let iterators = List.init 20 (fun _ -> orphan_iterator ()) in
  collect_and_reuse (fun () -> attributes_of "<s>struck</s>");
  List.iter (check_ranges "ranges") iterators

let test_attr_iterator_ignores_changes () =
  let attributes = attributes_of markup in
  let iterator = Attr_list.get_iterator attributes in
  let wide =
    match Attr_list.get_attributes attributes with
    | first :: _ -> Attribute.copy first
    | [] -> fail "no attributes"
  in
  Attribute.update ~start_index:0 ~end_index:20 wide;
  Attr_list.change attributes wide;
  Attr_list.splice attributes (attributes_of "<s>struck</s>") 0 6;
  check_ranges "ranges before the change" iterator

(* ========== Script iterators ========== *)

let count_scripts iterator =
  let rec count n = if Script_iter.next iterator then count (n + 1) else n in
  count 1

let mixed_scripts = "latin \xce\xb5\xce\xbb\xce\xbb \xd0\xba\xd0\xb8\xd1\x80"

let test_script_iter_copies_text () =
  let text = Bytes.of_string mixed_scripts in
  let iterator = Script_iter.new_ (Bytes.unsafe_to_string text) in
  (* Stands in for the collector, which can move the string or free it. *)
  Bytes.fill text 0 (Bytes.length text) 'x';
  check int "scripts" 3 (count_scripts iterator)

(* ========== Layout lines ========== *)

let line_sources =
  [
    ("get_line", fun layout -> Layout.get_line layout 0);
    ("get_line_readonly", fun layout -> Layout.get_line_readonly layout 0);
    ("get_lines", fun layout -> List.nth_opt (Layout.get_lines layout) 0);
    ( "get_lines_readonly",
      fun layout -> List.nth_opt (Layout.get_lines_readonly layout) 0 );
    ( "Layout_iter.get_line",
      fun layout -> Layout_iter.get_line (Layout.get_iter layout) );
    ( "Layout_iter.get_line_readonly",
      fun layout -> Layout_iter.get_line_readonly (Layout.get_iter layout) );
    ("ref", fun layout -> Option.bind (Layout.get_line layout 0) Layout_line.ref);
  ]

let[@inline never] orphan_line get_line =
  present "line" (get_line (layout_of "some text"))

let test_line_outlives_layout get_line () =
  let line = orphan_line get_line in
  collect_and_reuse (fun () -> layout_of "other");
  check bool "layout" true (Option.is_some (Layout_line.layout line));
  check int "start of the line" 0 (Layout_line.index_to_x line 0 false);
  check bool "end of the line" true (Layout_line.index_to_x line 8 true > 0);
  check int "ranges" 2 (Array.length (Layout_line.get_x_ranges line 0 4))

let test_line_of_changed_layout () =
  let layout = layout_of "some text" in
  let line = present "line" (Layout.get_line layout 0) in
  Layout.set_text layout "";
  check int "length" 9 (Layout_line.get_length line);
  check bool "ref" true (Option.is_some (Layout_line.ref line));
  let raises name f =
    check_raises name
      (Invalid_argument
         (Printf.sprintf
            "pango_layout_line_%s: the layout of the PangoLayoutLine is NULL"
            name))
      (fun () -> ignore (f ()))
  in
  raises "index_to_x" (fun () -> Layout_line.index_to_x line 0 false);
  raises "x_to_index" (fun () -> ignore (Layout_line.x_to_index line 0));
  raises "get_x_ranges" (fun () -> ignore (Layout_line.get_x_ranges line 0 4));
  raises "get_extents" (fun () -> ignore (Layout_line.get_extents line));
  raises "get_pixel_extents" (fun () ->
      ignore (Layout_line.get_pixel_extents line));
  raises "get_height" (fun () -> Layout_line.get_height line)

let () =
  run "Borrowed records"
    [
      ( "Attr_iterator",
        [
          test_case "outlives its list" `Quick
            (require_gtk test_attr_iterator_outlives_list);
          test_case "ignores changes to its list" `Quick
            (require_gtk test_attr_iterator_ignores_changes);
        ] );
      ( "Script_iter",
        [ test_case "copies its text" `Quick test_script_iter_copies_text ] );
      ( "Layout_line",
        List.map
          (fun (name, get_line) ->
            test_case
              (name ^ " outlives its layout")
              `Quick
              (require_gtk (test_line_outlives_layout get_line)))
          line_sources
        @ [
            test_case "of a changed layout" `Quick
              (require_gtk test_line_of_changed_layout);
          ] );
    ]
