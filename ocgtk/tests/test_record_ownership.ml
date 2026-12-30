(** Who frees a record, exercised through the generated stubs.

    A record that C lends out has to be copied, one that C hands over has to be
    freed exactly once, and one that a C function consumes has to be a copy. A
    mistake shows up as a wrong value, a crash in a finaliser, or growth, so
    each test drops its records, runs the finalisers and churns the allocator,
    then uses the objects again. *)

open Alcotest
open Ocgtk
module Rect = Ocgraphene.Raw.Rect
module Vec2 = Ocgraphene.Raw.Vec2
module Point = Ocgraphene.Raw.Point
module Size = Ocgraphene.Raw.Size
module Transform = Ocgsk.Raw.Transform
module Layout = Ocpango.Raw.Layout
module Layout_line = Ocpango.Raw.Layout_line
module Attr_list = Ocpango.Raw.Attr_list
module Rgb_a = Ocgdk.Raw.Rgb_a

let require_gtk = Gtk_test_helpers.require_gtk

let run_finalisers () =
  Gc.full_major ();
  Gc.full_major ();
  (* Reuse freed blocks, so that a stale pointer reads something else. *)
  for _ = 1 to 200 do
    ignore (Sys.opaque_identity (Vec2.init 77.0 77.0))
  done

(* Runs [f] many times, with the finalisers of each batch run in between. *)
let stress f =
  for _ = 1 to 20 do
    for _ = 1 to 50 do
      ignore (Sys.opaque_identity (f ()))
    done;
    run_finalisers ()
  done

let point x y = Point.make ~x ~y

let rect x y width height =
  Rect.make ~origin:(point x y) ~size:(Size.make ~width ~height)

let same_point =
  testable (fun ppf _ -> Format.pp_print_string ppf "point") Point.equal

let present label = function
  | Some value -> value
  | None -> failf "%s: expected Some, got None" label

(* ========== Records a stub receives in its own C variable ========== *)

let test_out_record_outlives_the_call () =
  let rect = rect 0.0 0.0 10.0 20.0 in
  let centres = List.init 50 (fun _ -> Rect.get_center rect) in
  run_finalisers ();
  List.iter (check same_point "centre" (point 5.0 10.0)) centres;
  stress (fun () -> Rect.get_center rect)

let test_out_record_array_elements_are_separate () =
  let rect = rect 1.0 2.0 3.0 4.0 in
  let vertices = Rect.get_vertices rect in
  run_finalisers ();
  check int "four corners" 4 (Array.length vertices);
  check (float 1e-6) "x of the third corner" 4.0 (Vec2.get_x vertices.(2));
  stress (fun () -> Rect.get_vertices rect)

let test_widget_colour_is_copied () =
  let label = Raw.Label.new_ (Some "colour") in
  let colour () = Raw.Widget.get_color (label :> Raw.Widget.t) in
  let first = colour () in
  let expected = Rgb_a.to_string first in
  stress colour;
  check string "colour" expected (Rgb_a.to_string first)

(* ========== Methods that consume their instance or an argument ========== *)

let test_consumed_instance_stays_usable () =
  let start = Transform.new_ () in
  let base = present "translate" (Transform.translate start (point 3.0 4.0)) in
  let expected = Transform.to_string base in
  stress (fun () -> Transform.translate base (point 1.0 1.0));
  stress (fun () -> Transform.invert base);
  check string "unchanged" expected (Transform.to_string base)

let test_consumed_argument_stays_usable () =
  let base = Transform.new_ () in
  let other = present "scale" (Transform.scale base 2.0 3.0) in
  let expected = Transform.to_string other in
  let start = present "translate" (Transform.translate base (point 1.0 2.0)) in
  stress (fun () -> Transform.transform start (Some other));
  check string "unchanged" expected (Transform.to_string other)

let layout_of ~markup =
  let label = Raw.Label.new_ None in
  let layout =
    Raw.Widget.create_pango_layout (label :> Raw.Widget.t) (Some "")
  in
  Layout.set_markup layout markup (-1);
  layout

let test_inserted_attribute_stays_usable () =
  let layout = layout_of ~markup:"<b>bold</b> and <i>italic</i>" in
  let attributes =
    Attr_list.get_attributes
      (present "attributes" (Layout.get_attributes layout))
  in
  check int "two attributes" 2 (List.length attributes);
  let insert_all () =
    let copy = Attr_list.new_ () in
    List.iter (Attr_list.insert copy) attributes;
    Attr_list.get_attributes copy
  in
  stress insert_all;
  List.iter2
    (fun a b -> check bool "equal" true (Ocpango.Raw.Attribute.equal a b))
    attributes (insert_all ())

(* ========== Lists and arrays that C keeps ========== *)

let test_borrowed_list_elements () =
  let layout = layout_of ~markup:"one\ntwo\nthree" in
  let total_length () =
    Layout.get_lines layout
    |> List.fold_left (fun sum line -> sum + Layout_line.get_length line) 0
  in
  check int "characters" 11 (total_length ());
  stress (fun () -> Layout.get_lines layout);
  check int "characters after GC" 11 (total_length ());
  check int "lines" 3 (Layout.get_line_count layout)

let test_list_order () =
  let lengths () =
    Layout.get_lines (layout_of ~markup:"a\nbb\nccc")
    |> List.map Layout_line.get_length
  in
  check (list int) "first line first" [ 1; 2; 3 ] (lengths ());
  check (list int) "one element" [ 1 ]
    (Layout.get_lines (layout_of ~markup:"a") |> List.map Layout_line.get_length);
  stress lengths;
  check (list int) "after GC" [ 1; 2; 3 ] (lengths ())

let test_borrowed_object_elements () =
  let label = Raw.Label.new_ None in
  let context = Raw.Widget.get_pango_context (label :> Raw.Widget.t) in
  let count () = Array.length (Ocpango.Raw.Context.list_families context) in
  let expected = count () in
  for _ = 1 to 10 do
    ignore (Sys.opaque_identity (Ocpango.Raw.Context.list_families context));
    run_finalisers ()
  done;
  check int "families" expected (count ())

let test_borrowed_object_result () =
  let builder =
    Raw.Builder.new_from_string
      {|<interface><object class="GtkLabel" id="label"/></interface>|} (-1)
  in
  stress (fun () -> Raw.Builder.get_object builder "label");
  stress (fun () -> Raw.Builder.get_objects builder);
  check bool "still there" true
    (Option.is_some (Raw.Builder.get_object builder "label"))

(* ========== Memory stays bounded ========== *)

(* Resident pages, on the systems that report them. *)
let resident_pages () =
  match open_in "/proc/self/statm" with
  | exception Sys_error _ -> None
  | channel ->
      Fun.protect
        ~finally:(fun () -> close_in channel)
        (fun () ->
          Scanf.sscanf (input_line channel) "%d %d" (fun _ rss -> Some rss))

let check_bounded ~count f () =
  let batch () =
    for i = 1 to count do
      ignore (Sys.opaque_identity (f ()));
      if i mod 5_000 = 0 then Gc.full_major ()
    done
  in
  batch ();
  match resident_pages () with
  | None -> skip ()
  | Some before ->
      batch ();
      let grown = Option.value (resident_pages ()) ~default:before - before in
      (* One lost block per call would be at least 32 bytes each. *)
      let one_leak_per_call = count * 32 / 4096 in
      check bool
        (Printf.sprintf "grew by %d pages, a leak grows by %d" grown
           one_leak_per_call)
        true
        (grown < one_leak_per_call / 2)

let count = 200_000

let test_constructor_does_not_leak =
  check_bounded ~count (fun () -> Raw.Border.new_ ())

let test_returned_record_does_not_leak () =
  let vector = Vec2.init 3.0 4.0 in
  check_bounded ~count (fun () -> Vec2.normalize vector) ()

let test_returned_value_record_does_not_leak () =
  let rect = rect 0.0 0.0 10.0 20.0 in
  check_bounded ~count (fun () -> Rect.get_center rect) ()

let test_gvalue_of_value_record_does_not_leak () =
  let point = point 1.0 2.0 in
  check_bounded ~count (fun () -> Point.of_value (Point.to_value point)) ()

let test_consuming_call_does_not_leak () =
  let base = Transform.new_ () in
  let offset = point 1.0 2.0 in
  check_bounded ~count (fun () -> Transform.translate base offset) ()

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "Record ownership"
    [
      ( "out parameters",
        [
          case "record outlives the call" test_out_record_outlives_the_call;
          case "array elements are separate"
            test_out_record_array_elements_are_separate;
          case "widget colour is copied"
            (Gtk_test_helpers.require_gtk_version 4 10 0
               test_widget_colour_is_copied);
        ] );
      ( "consuming calls",
        [
          case "instance stays usable" test_consumed_instance_stays_usable;
          case "argument stays usable" test_consumed_argument_stays_usable;
          case "attribute stays usable" test_inserted_attribute_stays_usable;
        ] );
      ( "borrowed results",
        [
          case "list of records" test_borrowed_list_elements;
          case "list order" test_list_order;
          case "array of objects" test_borrowed_object_elements;
          case "object" test_borrowed_object_result;
        ] );
      ( "leaks",
        [
          case "constructor" test_constructor_does_not_leak;
          case "returned record" test_returned_record_does_not_leak;
          case "returned value record" test_returned_value_record_does_not_leak;
          case "GValue of a value record"
            test_gvalue_of_value_record_does_not_leak;
          case "consuming call" test_consuming_call_does_not_leak;
        ] );
    ]
