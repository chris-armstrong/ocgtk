(** Functions that take an array and its length.

    C is told the length of the OCaml array, whatever count the caller gives. *)

open Alcotest
open Ocglib
open Ocgtk
module Tree_path = Raw.Tree_path
module List_store = Raw.List_store
module Value = Gobject.Value

let require_gtk = Gtk_test_helpers.require_gtk

let test_constructor_ignores_count () =
  let depth count =
    Tree_path.new_from_indicesv [| 4; 5 |] (Gsize.of_int count)
    |> Tree_path.get_depth
  in
  check (list int) "depth" [ 2; 2; 2 ] (List.map depth [ 2; 1000; 0 ])

let int_value n =
  let value = Value.create Gobject.Type.int_ in
  Value.set_int value n;
  value

let store () = List_store.newv 1000 [| Gobject.Type.int_; Gobject.Type.int_ |]

let test_count_before_array () =
  let model = Raw.Tree_model.from_gobject (store ()) in
  check int "columns" 2 (Raw.Tree_model.get_n_columns model)

let test_arrays_that_share_a_count () =
  let store = store () in
  let insert columns values =
    ignore (List_store.insert_with_valuesv store 0 columns values 1000)
  in
  insert [| 0; 1 |] [| int_value 1; int_value 2 |];
  check_raises "too few values"
    (Invalid_argument
       "gtk_list_store_insert_with_valuesv.values: expected 2 elements, got 1")
    (fun () -> insert [| 0; 1 |] [| int_value 1 |]);
  let model = Raw.Tree_model.from_gobject store in
  check int "rows" 1 (Raw.Tree_model.iter_n_children model None)

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "Array lengths"
    [
      ( "count",
        [
          case "constructor ignores it" test_constructor_ignores_count;
          case "before its array" test_count_before_array;
          case "shared by two arrays" test_arrays_that_share_a_count;
        ] );
    ]
