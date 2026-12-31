(** The fields of boxed and reference counted records.

    Every value read from a record has to outlive it, and a setter must neither
    leak nor free what another record uses, so the tests drop the originals, run
    the collector and look again. *)

open Alcotest
open Ocgtk
module Node_info = Ocgio.D_bus_node_info
module Interface_info = Ocgio.D_bus_interface_info
module Method_info = Ocgio.D_bus_method_info
module Arg_info = Ocgio.D_bus_arg_info
module Property_info = Ocgio.D_bus_property_info
module Annotation_info = Ocgio.D_bus_annotation_info
module File_info_list = Ocgio.File_attribute_info_list
module File_info = Ocgio.File_attribute_info
module Attribute = Ocpango.Attribute
module Attr_list = Ocpango.Attr_list
module Glyph_info = Ocpango.Glyph_info
module Glyph_string = Ocpango.Glyph_string
module Glyph_item = Ocpango.Glyph_item
module Item = Ocpango.Item
module Layout_line = Ocpango.Layout_line

let present label = function
  | Some value -> value
  | None -> failf "%s: expected Some, got None" label

(* Runs [f] many times, with a collection between batches. *)
let stress f =
  for _ = 1 to 20 do
    for _ = 1 to 50 do
      ignore (Sys.opaque_identity (f ()))
    done;
    Gc.full_major ()
  done

(* ========== Reference counted ========== *)

let xml =
  {|<node>
      <interface name="org.example.Shape">
        <annotation name="org.example.Kind" value="test"/>
        <method name="Resize">
          <arg name="width" type="i" direction="in"/>
          <arg type="s" direction="out"/>
        </method>
        <property name="Area" type="d" access="read"/>
      </interface>
      <node name="child"/>
    </node>|}

let parse () =
  match Node_info.new_for_xml xml with
  | Ok node -> node
  | Error error -> failf "introspection XML: %s" (GError.message error)

let only label = function
  | [| value |] -> value
  | values -> failf "%s: expected one, got %d" label (Array.length values)

let test_introspection_data () =
  let interface = only "interfaces" (Node_info.interfaces (parse ())) in
  stress parse;
  check string "interface" "org.example.Shape" (Interface_info.name interface);
  let method_ = only "methods" (Interface_info.methods interface) in
  check string "method" "Resize" (Method_info.name method_);
  let argument = only "in_args" (Method_info.in_args method_) in
  check (option string) "argument" (Some "width") (Arg_info.name argument);
  check string "signature" "i" (Arg_info.signature argument);
  let property = only "properties" (Interface_info.properties interface) in
  check bool "flags" true (Property_info.flags property = [ `READABLE ]);
  let annotation = only "annotations" (Interface_info.annotations interface) in
  check (pair string string) "annotation"
    ("org.example.Kind", "test")
    (Annotation_info.key annotation, Annotation_info.value annotation);
  stress (fun () -> Interface_info.methods interface)

let test_null_string_and_array () =
  let node = parse () in
  check (option string) "path" None (Node_info.path node);
  let child = only "nodes" (Node_info.nodes node) in
  check (option string) "child path" (Some "child") (Node_info.path child);
  check int "no interfaces" 0 (Array.length (Node_info.interfaces child))

let test_counted_array_of_structs () =
  let entries = File_info_list.new_ () in
  check int "empty" 0 (Array.length (File_info_list.infos entries));
  File_info_list.add entries "user::b" `STRING [];
  File_info_list.add entries "user::a" `STRING [];
  let infos = File_info_list.infos entries in
  stress (fun () -> File_info_list.infos entries);
  check (array string) "names" [| "user::a"; "user::b" |]
    (Array.map (fun (info : File_info.t) -> info.name) infos)

let test_line_and_its_layout =
  Gtk_test_helpers.require_gtk @@ fun () ->
  let label = new Label.label (Raw.Label.new_ None) in
  let layout = label#create_pango_layout (Some "one\ntwo!") in
  let line = present "line" (layout#get_line 1) in
  check int "start_index" 4 (Layout_line.start_index line);
  check int "length" 4 (Layout_line.length line);
  let same = present "layout" (Layout_line.layout line) in
  stress (fun () -> Layout_line.layout line);
  check string "a live object" "one\ntwo!" (same#get_text ());
  layout#set_text "other";
  check bool "the line has left the layout" true
    (Option.is_none (Layout_line.layout line))

(* ========== Boxed ========== *)

(* Only markup gives OCaml an attribute. *)
let bold () =
  let layout =
    (new Label.label (Raw.Label.new_ None))#create_pango_layout (Some "")
  in
  layout#set_markup "<b>bold</b> text";
  match
    Attr_list.get_attributes (present "list" (layout#get_attributes ()))
  with
  | [ attribute ] -> attribute
  | attributes -> failf "expected one, got %d" (List.length attributes)

let range attribute =
  (Attribute.start_index attribute, Attribute.end_index attribute)

let test_attribute_range =
  Gtk_test_helpers.require_gtk @@ fun () ->
  let attribute = bold () in
  check (pair int int) "parsed" (0, 4) (range attribute);
  let original = Attribute.copy attribute in
  Attribute.set_start_index attribute 2;
  Attribute.update ~end_index:9 attribute;
  check (pair int int) "changed" (2, 9) (range attribute);
  check (pair int int) "the copy has not" (0, 4) (range original);
  check_raises "out of range"
    (Invalid_argument
       "Pango.Attribute.end_index: -1 is not between 0 and 4294967295")
    (fun () -> Attribute.set_end_index attribute (-1));
  let attributes = Attr_list.new_ () in
  Attr_list.insert attributes attribute;
  Attribute.set_start_index attribute 5;
  check
    (list (pair int int))
    "the list has its own"
    [ (2, 9) ]
    (List.map range (Attr_list.get_attributes attributes))

let glyph number =
  Glyph_info.make ~glyph:number
    ~geometry:
      (Ocpango.Glyph_geometry.make ~width:(number * 10) ~x_offset:0 ~y_offset:0)
    ~attr:
      (Ocpango.Glyph_vis_attr.make ~is_cluster_start:true ~is_color:false ())

let glyph_string numbers =
  let string = Glyph_string.new_ () in
  Glyph_string.set_size string (List.length numbers);
  Glyph_string.set_glyphs string (Array.of_list (List.map glyph numbers));
  string

let numbers string =
  Glyph_string.glyphs string
  |> Array.map (fun (info : Glyph_info.t) -> info.glyph)

let test_glyphs () =
  check (array int) "new" [||] (numbers (Glyph_string.new_ ()));
  let string = glyph_string [ 1; 2; 3 ] in
  let copy = Glyph_string.copy string in
  check (array int) "set" [| 1; 2; 3 |] (numbers string);
  check int "seen by Pango" 60 (Glyph_string.get_width string);
  check int "one cluster each" 3
    (Array.length (Glyph_string.log_clusters string));
  check_raises "another length"
    (Invalid_argument "Pango.GlyphString.glyphs: expected 3 elements, got 1")
    (fun () -> Glyph_string.update ~glyphs:[| glyph 9 |] string);
  Glyph_string.update ~glyphs:(Array.map glyph [| 4; 5; 6 |]) string;
  check (array int) "updated" [| 4; 5; 6 |] (numbers string);
  check (array int) "the copy is not" [| 1; 2; 3 |] (numbers copy)

let test_item () =
  let item = Item.new_ () in
  Item.update ~offset:3 ~length:2 ~num_chars:1 item;
  check (list int) "fields" [ 3; 2; 1 ]
    [ Item.offset item; Item.length item; Item.num_chars item ];
  check bool "no font" true (Option.is_none (Item.analysis item).font)

let test_nested_records () =
  let item = Item.new_ () in
  Item.set_length item 3;
  let make () = Glyph_item.make ~item ~glyphs:(glyph_string [ 1; 2 ]) () in
  let glyph_item = make () in
  stress make;
  Item.set_length item 7;
  check int "holds a copy" 3 (Item.length (Glyph_item.item glyph_item));
  Item.set_length (Glyph_item.item glyph_item) 8;
  check int "returns a copy" 3 (Item.length (Glyph_item.item glyph_item));
  let nested = Glyph_item.glyphs glyph_item in
  stress (fun () ->
      Glyph_item.set_item glyph_item item;
      Glyph_item.set_glyphs glyph_item (glyph_string [ 3 ]));
  check int "set" 7 (Item.length (Glyph_item.item glyph_item));
  check (array int) "set" [| 3 |] (numbers (Glyph_item.glyphs glyph_item));
  check (array int) "read before that" [| 1; 2 |] (numbers nested);
  (* A record's own field: the copy is made before the old one is freed. *)
  Glyph_item.set_item glyph_item (Glyph_item.item glyph_item);
  check int "set to itself" 7 (Item.length (Glyph_item.item glyph_item))

let () =
  run "Record accessors"
    [
      ( "reference counted",
        [
          test_case "Introspection data" `Quick test_introspection_data;
          test_case "NULL string and array" `Quick test_null_string_and_array;
          test_case "Counted array of structs" `Quick
            test_counted_array_of_structs;
          test_case "Line and its layout" `Quick test_line_and_its_layout;
        ] );
      ( "boxed",
        [
          test_case "Attribute range" `Quick test_attribute_range;
          test_case "Glyphs" `Quick test_glyphs;
          test_case "Item" `Quick test_item;
          test_case "Nested records" `Quick test_nested_records;
        ] );
    ]
