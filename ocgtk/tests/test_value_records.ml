(** Plain data structs as immutable OCaml records.

    Each record is converted at the call, so the tests send one to C and read it
    back: through functions, GValues, properties, arrays and signals. *)

open Alcotest
open Ocgtk
module Value = Gobject.Value
module Closure = Gobject.Closure
module Rectangle = Ocgdk.Raw.Rectangle
module Rgb_a = Ocgdk.Raw.Rgb_a
module Rounded_rect = Ocgsk.Raw.Rounded_rect
module Size = Ocgraphene.Raw.Size
module Rect = Ocgraphene.Raw.Rect
module Point = Ocgraphene.Raw.Point
module Log_attr = Ocpango.Raw.Log_attr
module Pango_color = Ocpango.Raw.Color
module Pango_matrix = Ocpango.Raw.Matrix

external emit_color_activated : 'a Gobject.obj -> Value.t -> unit
  = "ml_test_emit_color_activated"
(** Emits [GtkColorChooser::color-activated] with the colour in the value. *)

let require_gtk = Gtk_test_helpers.require_gtk
let near = float 1e-6
let rectangle x y width height = Rectangle.make ~x ~y ~width ~height

let rectangle_testable =
  testable
    (fun ppf (r : Rectangle.t) ->
      Format.fprintf ppf "%d,%d %dx%d" r.x r.y r.width r.height)
    Rectangle.equal

let colour_testable =
  testable
    (fun ppf colour -> Format.pp_print_string ppf (Rgb_a.to_string colour))
    Rgb_a.equal

let red = Rgb_a.make ~red:1.0 ~green:0.0 ~blue:0.0 ~alpha:0.5

(* ========== Fields ========== *)

let test_all_float_record () =
  match Rgb_a.parse "rgba(255,0,0,0.5)" with
  | None -> fail "colour not parsed"
  | Some colour ->
      check near "red" 1.0 colour.red;
      check near "green" 0.0 colour.green;
      check near "alpha" 0.5 colour.alpha;
      check colour_testable "built in OCaml" red colour;
      let opaque = { colour with alpha = 1.0 } in
      check bool "changed copy" true (Rgb_a.is_opaque opaque);
      check bool "original" false (Rgb_a.is_opaque colour)

let test_failed_parse_is_none () =
  check bool "None" true (Option.is_none (Rgb_a.parse "no such colour"))

let test_integer_record () =
  check rectangle_testable "union" (rectangle 0 0 30 40)
    (Rectangle.union (rectangle 0 0 10 10) (rectangle 20 20 10 20));
  let largest = Int32.to_int Int32.max_int in
  check rectangle_testable "greatest and least int"
    (rectangle largest (-largest - 1) 0 0)
    (Rectangle.of_value
       (Rectangle.to_value (rectangle largest (-largest - 1) 0 0)))

let test_integer_out_of_range () =
  let too_large = Int32.to_int Int32.max_int + 1 in
  match Rectangle.to_value (rectangle 0 0 too_large 0) with
  | (_ : Value.t) -> fail "expected Invalid_argument"
  | exception Invalid_argument message ->
      check bool
        ("names the field: " ^ message)
        true
        (String.starts_with ~prefix:"Gdk.Rectangle.width:" message)

let corners =
  Array.init 4 (fun i ->
      Size.make ~width:(float_of_int i) ~height:(float_of_int (i + 1)))

let rounded_rect ~corner =
  Rounded_rect.make ~corner
    ~bounds:
      (Rect.make ~origin:(Point.make ~x:1.0 ~y:2.0)
         ~size:(Size.make ~width:100.0 ~height:50.0))

let test_nested_and_array_fields () =
  let offset = Rounded_rect.offset (rounded_rect ~corner:corners) 10.0 20.0 in
  check near "x" 11.0 offset.bounds.origin.x;
  check near "y" 22.0 offset.bounds.origin.y;
  check
    (array (pair near near))
    "corners"
    [| (0., 1.); (1., 2.); (2., 3.); (3., 4.) |]
    (Array.map (fun (s : Size.t) -> (s.width, s.height)) offset.corner)

let test_array_field_of_wrong_length () =
  let three = rounded_rect ~corner:(Array.sub corners 0 3) in
  check_raises "three corners"
    (Invalid_argument "Gsk.RoundedRect.corner: expected 4 elements, got 3")
    (fun () -> ignore (Rounded_rect.offset three 1.0 1.0))

let test_method_that_changes_its_record () =
  let start =
    Pango_matrix.make ~xx:1.0 ~xy:0.0 ~yx:0.0 ~yy:1.0 ~x0:0.0 ~y0:0.0
  in
  let scaled = Pango_matrix.scale start 2.0 3.0 in
  check near "xx" 2.0 scaled.xx;
  check near "yy" 3.0 scaled.yy;
  check near "unchanged" 1.0 start.xx

let test_parse_with_another_result () =
  match Pango_color.parse_with_alpha "#ff000080" with
  | None -> fail "colour not parsed"
  | Some (colour, alpha) ->
      check int "red" 0xffff (UInt16.to_int colour.red);
      check int "blue" 0 (UInt16.to_int colour.blue);
      check int "alpha" 0x8080 (UInt16.to_int alpha);
      check bool "None on failure" true
        (Option.is_none (Pango_color.parse_with_alpha "#zz"))

let test_flags_in_an_array () =
  let label = Raw.Label.new_ None in
  let text = "one two" in
  let layout =
    Raw.Widget.create_pango_layout (label :> Raw.Widget.t) (Some text)
  in
  let attributes = Ocpango.Raw.Layout.get_log_attrs layout in
  check int "one for each position"
    (String.length text + 1)
    (Array.length attributes);
  (* The position after the text has no character, so it has nothing to say
     about white space. *)
  let characters = Array.sub attributes 0 (String.length text) in
  let positions ?(attributes = attributes) select =
    Array.to_list attributes
    |> List.mapi (fun i attribute -> if select attribute then Some i else None)
    |> List.filter_map Fun.id
  in
  check (list int) "word starts" [ 0; 4 ]
    (positions (fun (a : Log_attr.t) -> a.is_word_start));
  check (list int) "word ends" [ 3; 7 ]
    (positions (fun (a : Log_attr.t) -> a.is_word_end));
  check (list int) "white" [ 3 ]
    (positions ~attributes:characters (fun (a : Log_attr.t) -> a.is_white))

(* ========== GValues ========== *)

let test_gvalue_round_trip () =
  check colour_testable "colour" red (Rgb_a.of_value (Rgb_a.to_value red));
  let r = rectangle 1 2 3 4 in
  check rectangle_testable "rectangle" r
    (Rectangle.of_value (Rectangle.to_value r))

let test_gvalue_of_another_type () =
  match Rgb_a.of_value (Rectangle.to_value (rectangle 1 2 3 4)) with
  | (_ : Rgb_a.t) -> fail "expected Invalid_argument"
  | exception Invalid_argument _ -> ()

let test_gvalue_without_a_record () =
  match Rgb_a.of_value (Value.create (Rgb_a.gtype ())) with
  | (_ : Rgb_a.t) -> fail "expected Failure"
  | exception Failure _ -> ()

(* ========== Properties ========== *)

let test_nullable_property () =
  let tag = Text_tag.new_ None in
  let check_colour = check (option colour_testable) in
  check_colour "not set" None tag#foreground_rgba;
  tag#set_foreground_rgba (Some red);
  check_colour "set" (Some red) tag#foreground_rgba;
  check bool "GTK sees it" true tag#foreground_set;
  tag#set_foreground_rgba None;
  check_colour "cleared" None tag#foreground_rgba

(* ========== Signals ========== *)

let overlay_with_child () =
  let overlay = Overlay.new_ () in
  let child = Label.new_ (Some "child") in
  overlay#add_overlay (child :> Widget.widget_t);
  (overlay, child)

(* GTK asks for each child's position when it lays the overlay out. *)
let child_size ((overlay : Overlay.overlay_t), child) =
  ignore (Raw.Widget.measure overlay#as_widget `HORIZONTAL (-1));
  overlay#allocate 200 200 (-1) None;
  (child#get_width (), child#get_height ())

let child_size_with callback =
  let overlay, child = overlay_with_child () in
  ignore (overlay#on_get_child_position ~callback ());
  child_size (overlay, child)

let check_size = check (pair int int)

let test_signal_that_fills_a_record () =
  check_size "the handler's record" (150, 120)
    (child_size_with (fun ~widget:_ -> Some (rectangle 5 6 150 120)))

let test_signal_left_to_the_default_handler () =
  check_size "same as with no handler"
    (child_size (overlay_with_child ()))
    (child_size_with (fun ~widget:_ -> None))

let test_exception_in_handler () =
  check_size "same as with no handler"
    (child_size (overlay_with_child ()))
    (child_size_with (fun ~widget:_ -> failwith "expected by the test"))

let test_argument_is_gone_after_the_handler () =
  let overlay, child = overlay_with_child () in
  let kept = ref None in
  ignore
    (Gobject.Signal.connect overlay#as_overlay ~name:"get-child-position"
       ~after:false
       ~callback:(Closure.create (fun argv -> kept := Some argv)));
  ignore (child_size (overlay, child));
  match !kept with
  | None -> fail "the handler did not run"
  | Some argv ->
      check_raises "Failure"
        (Failure "closure argument: the signal handler has returned") (fun () ->
          Rectangle.set_closure_arg argv ~pos:2 (rectangle 0 0 1 1))

let test_signal_that_passes_a_record () =
  let chooser = Color_chooser_widget.new_ () in
  let received = ref None in
  ignore
    (chooser#on_color_activated
       ~callback:(fun ~color -> received := Some color)
       ());
  emit_color_activated chooser#as_color_chooser_widget (Rgb_a.to_value red);
  check (option colour_testable) "colour" (Some red) !received

(* ========== Garbage collection ========== *)

let test_conversions_under_gc_pressure () =
  let control = Gc.get () in
  Fun.protect
    ~finally:(fun () -> Gc.set control)
    (fun () ->
      (* A small minor heap makes most calls collect while a record is only
         partly built. *)
      Gc.set { control with minor_heap_size = 256 };
      for i = 1 to 20_000 do
        let shift = float_of_int (i mod 7) in
        let offset =
          Rounded_rect.offset (rounded_rect ~corner:corners) shift 0.0
        in
        if
          not
            (Float.equal offset.bounds.origin.x (1.0 +. shift)
            && Float.equal offset.corner.(3).height 4.0)
        then failf "wrong record at iteration %d" i
      done)

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "Value records"
    [
      ( "fields",
        [
          case "all floats" test_all_float_record;
          case "failed parse" test_failed_parse_is_none;
          case "integers" test_integer_record;
          case "integer out of range" test_integer_out_of_range;
          case "nested and array fields" test_nested_and_array_fields;
          case "array of the wrong length" test_array_field_of_wrong_length;
          case "method that changes its record"
            test_method_that_changes_its_record;
          case "parse with another result" test_parse_with_another_result;
          case "flags in an array" test_flags_in_an_array;
        ] );
      ( "GValues",
        [
          case "round trip" test_gvalue_round_trip;
          case "another type" test_gvalue_of_another_type;
          case "no record" test_gvalue_without_a_record;
        ] );
      ("properties", [ case "nullable" test_nullable_property ]);
      ( "signals",
        [
          case "handler fills a record" test_signal_that_fills_a_record;
          case "handler returns None" test_signal_left_to_the_default_handler;
          case "handler raises" test_exception_in_handler;
          case "argument after the handler"
            test_argument_is_gone_after_the_handler;
          case "handler takes a record" test_signal_that_passes_a_record;
        ] );
      ( "garbage collection",
        [ case "small minor heap" test_conversions_under_gc_pressure ] );
    ]
