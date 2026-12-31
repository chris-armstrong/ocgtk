(** Tests of the functions that take or return an array, or take a string, along
    with its length.

    OCaml sees only the array or string. The stub gives C its length, or uses
    the length it gets from C. An array that C expects to have a fixed size must
    have that size. *)

open Alcotest
open Ocglib
open Ocgtk
module Tree_path = Raw.Tree_path
module List_store = Raw.List_store
module Value = Gobject.Value

let require_gtk = Gtk_test_helpers.require_gtk

let test_round_trip () =
  let path = Tree_path.new_from_indicesv [| 4; 5 |] in
  check int "depth" 2 (Tree_path.get_depth path);
  check
    (option (array int))
    "indices"
    (Some [| 4; 5 |])
    (Tree_path.get_indices_with_depth path)

let test_layer2_result () =
  let settings = Print_settings.new_ () in
  settings#set_page_ranges [| Raw.Page_range.make ~start:1 ~end_:3 |];
  check int "ranges" 1 (Array.length (settings#get_page_ranges ()))

let accented = "h\u{e9}h\u{e9}"

let test_string_length_in_bytes () =
  let buffer = Raw.Text_buffer.new_ None in
  Raw.Text_buffer.set_text buffer accented;
  Raw.Text_buffer.insert_at_cursor buffer "!";
  check int "characters" 5 (Raw.Text_buffer.get_char_count buffer)

let test_string_length_in_characters () =
  let buffer = Raw.Entry_buffer.new_ (Some accented) in
  check string "all of it" accented (Raw.Entry_buffer.get_text buffer);
  check int "inserted" 4 (Raw.Entry_buffer.insert_text buffer 4 accented);
  check string "twice" (accented ^ accented) (Raw.Entry_buffer.get_text buffer);
  check string "no text" ""
    (Raw.Entry_buffer.get_text (Raw.Entry_buffer.new_ None))

let test_two_elements_per_length () =
  let label = Raw.Label.new_ None in
  let layout =
    Raw.Widget.create_pango_layout (label :> Raw.Widget.t) (Some "one two")
  in
  match Ocpango.Raw.Layout.get_line layout 0 with
  | None -> fail "expected a line"
  | Some line -> (
      match Ocpango.Raw.Layout_line.get_x_ranges line 0 3 with
      | [| start; end_ |] -> check bool "start < end" true (start < end_)
      | ranges -> failf "expected 2 numbers, got %d" (Array.length ranges))

let int_value n =
  let value = Value.create Gobject.Type.int_ in
  Value.set_int value n;
  value

let store () = List_store.newv [| Gobject.Type.int_; Gobject.Type.int_ |]

let test_length_before_array () =
  let model = Raw.Tree_model.from_gobject (store ()) in
  check int "columns" 2 (Raw.Tree_model.get_n_columns model)

let test_arrays_that_share_a_length () =
  let store = store () in
  let insert columns values =
    ignore (List_store.insert_with_valuesv store 0 columns values)
  in
  insert [| 0; 1 |] [| int_value 1; int_value 2 |];
  check_raises "too few values"
    (Invalid_argument
       "gtk_list_store_insert_with_valuesv.values: expected 2 elements, got 1")
    (fun () -> insert [| 0; 1 |] [| int_value 1 |]);
  let model = Raw.Tree_model.from_gobject store in
  check int "rows" 1 (Raw.Tree_model.iter_n_children model None)

let test_fixed_size_arrays () =
  let snapshot = Snapshot.new_ () in
  let corner = Ocgraphene.Size.make ~width:0.0 ~height:0.0 in
  let bounds =
    Ocgraphene.Rect.make
      ~origin:(Ocgraphene.Point.make ~x:0.0 ~y:0.0)
      ~size:(Ocgraphene.Size.make ~width:10.0 ~height:10.0)
  in
  let outline = Ocgsk.Rounded_rect.make ~bounds ~corner:(Array.make 4 corner) in
  let black = Ocgdk.Rgb_a.make ~red:0.0 ~green:0.0 ~blue:0.0 ~alpha:1.0 in
  let append widths colors =
    snapshot#append_border outline (Array.make widths 1.0)
      (Array.make colors black)
  in
  append 4 4;
  check_raises "too few widths"
    (Invalid_argument
       "gtk_snapshot_append_border.border_width: expected 4 elements, got 3")
    (fun () -> append 3 4);
  check_raises "too few colours"
    (Invalid_argument
       "gtk_snapshot_append_border.border_color: expected 4 elements, got 1")
    (fun () -> append 4 1)

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "Array lengths"
    [
      ( "length",
        [
          case "after its array, and as a result" test_round_trip;
          case "layer 2 result" test_layer2_result;
          case "string, in bytes" test_string_length_in_bytes;
          case "string, in characters" test_string_length_in_characters;
          case "two elements for each" test_two_elements_per_length;
          case "before its array" test_length_before_array;
          case "shared by two arrays" test_arrays_that_share_a_length;
        ] );
      ("fixed size", [ case "must match" test_fixed_size_arrays ]);
    ]
