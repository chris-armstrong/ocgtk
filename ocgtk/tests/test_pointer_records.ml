(** Structs that point to other memory, as immutable OCaml records.

    The strings are copied in both directions, so the tests drop the originals,
    run the collector and look at the copies. *)

open Alcotest
open Ocgtk
module Recent_data = Raw.Recent_data
module Recent_manager = Raw.Recent_manager
module Recent_info = Raw.Recent_info
module Pad_action_entry = Raw.Pad_action_entry
module Pad_controller = Raw.Pad_controller
module Attribute = Ocpango.Raw.Attribute
module Analysis = Ocpango.Raw.Analysis
module Language = Ocpango.Raw.Language
module Font_description = Ocpango.Raw.Font_description
module File_info_list = Ocgio.Raw.File_attribute_info_list
open Pointer_record_stubs

let require_gtk = Gtk_test_helpers.require_gtk

let present label = function
  | Some value -> value
  | None -> failf "%s: expected Some, got None" label

let ok label = function
  | Ok value -> value
  | Error error -> failf "%s: %s" label (GError.message error)

(* Runs [f] many times, with a collection between batches. *)
let stress f =
  for _ = 1 to 20 do
    for _ = 1 to 100 do
      ignore (Sys.opaque_identity (f ()))
    done;
    Gc.full_major ()
  done

(* Built at run time, so that the collector can move and free them. *)
let fresh text = String.concat "" [ text; "-"; string_of_int (Random.int 10) ]

(* ========== Both directions ========== *)

let check_recent label (expected : Recent_data.t) (actual : Recent_data.t) =
  check (option string) (label ^ " display_name") expected.display_name
    actual.display_name;
  check (option string) (label ^ " description") expected.description
    actual.description;
  check (list string) (label ^ " strings")
    [ expected.mime_type; expected.app_name; expected.app_exec ]
    [ actual.mime_type; actual.app_name; actual.app_exec ];
  check (array string) (label ^ " groups") expected.groups actual.groups;
  check bool (label ^ " is_private") expected.is_private actual.is_private

let full_data () =
  Recent_data.make ~display_name:(fresh "name") ~description:""
    ~mime_type:(fresh "text/plain") ~app_name:(fresh "app")
    ~app_exec:(fresh "exec")
    ~groups:[| fresh "one"; ""; fresh "three" |]
    ~is_private:true ()

let test_strings_survive_a_round_trip () =
  stress (fun () ->
      let data = full_data () in
      check_recent "full" data (round_trip data))

let test_fields_left_out_are_null () =
  let data =
    Recent_data.make ~mime_type:"text/plain" ~app_name:"a" ~app_exec:"b" ()
  in
  check (option string) "option" None data.description;
  check (array string) "array" [||] data.groups;
  check_recent "minimal" data (round_trip data)

let test_unexpected_null_raises () =
  check_raises "mime_type" (Failure "Gtk.RecentData.mime_type: unexpected NULL")
    (fun () -> ignore (all_null ()))

let test_references_in_a_record () =
  let label = Label.new_ (Some "text") in
  let context = Raw.Widget.get_pango_context label#as_widget in
  let font =
    Ocpango.Raw.Context.load_font context (font_description "Sans 12")
    |> present "font"
  in
  let language = language "en-gb" in
  let analysis =
    Analysis.make ~font ~language ~level:(UInt8.of_int 1)
      ~gravity:(UInt8.of_int 255) ()
  in
  stress (fun () -> analysis_round_trip analysis);
  let result = analysis_round_trip analysis in
  check int "level" 1 (UInt8.to_int result.level);
  check int "gravity" 255 (UInt8.to_int result.gravity);
  check int "flags" 0 (UInt8.to_int result.flags);
  check bool "the same font" true
    (Gobject.same font (present "result font" result.font));
  check string "language" "en-gb"
    (Language.to_string (present "result language" result.language));
  let empty =
    analysis_round_trip (Analysis.make ~level:UInt8.zero ~gravity:UInt8.zero ())
  in
  check bool "no font" true (Option.is_none empty.font);
  check bool "no language" true (Option.is_none empty.language)

(* ========== Functions that take one ========== *)

let test_record_argument () =
  let manager = Recent_manager.new_ () in
  let uri = "file:///tmp/ocgtk-test-recent" in
  let data =
    Recent_data.make ~display_name:"Shown name" ~description:"About it"
      ~mime_type:"text/x-ocaml" ~app_name:"ocgtk-test" ~app_exec:"ocgtk %u"
      ~is_private:true ()
  in
  stress (fun () -> Recent_manager.add_full manager uri data);
  check bool "added" true (Recent_manager.add_full manager uri data);
  let info =
    Recent_manager.lookup_item manager uri
    |> ok "lookup" |> present "recent item"
  in
  check string "display name" "Shown name" (Recent_info.get_display_name info);
  check string "description" "About it" (Recent_info.get_description info);
  check string "MIME type" "text/x-ocaml" (Recent_info.get_mime_type info);
  check bool "application" true (Recent_info.has_application info "ocgtk-test");
  check bool "private" true (Recent_info.get_private_hint info)

let test_array_argument () =
  let actions = Ocgio.Raw.Simple_action_group.new_ () in
  let controller =
    Pad_controller.new_ (Ocgio.Raw.Action_group.from_gobject actions) None
  in
  stress (fun () ->
      let entries =
        Array.init 5 (fun index ->
            Pad_action_entry.make ~type_:`BUTTON ~index ~mode:(-1)
              ~label:(fresh "label") ~action_name:(fresh "pad.action"))
      in
      Pad_controller.set_action_entries controller entries
        (Array.length entries);
      (* The stub counts the entries itself. *)
      Pad_controller.set_action_entries controller entries 1_000_000)

(* ========== Functions that return one ========== *)

let attribute text = attribute ("0 5 " ^ text)

let test_attribute_values () =
  let value name conversion text =
    let attribute = attribute text in
    stress (fun () -> conversion attribute);
    present name (conversion attribute)
  in
  let family = value "string" Attribute.as_string "family \"Some Font\"" in
  check string "string" "Some Font" family.value;
  let weight = value "int" Attribute.as_int "weight 700" in
  check int "int" 700 weight.value;
  let scale = value "float" Attribute.as_float "scale 1.5" in
  check (float 1e-6) "float" 1.5 scale.value;
  let colour = value "color" Attribute.as_color "foreground #ff0080" in
  check (list int) "color" [ 0xffff; 0; 0x8080 ]
    (List.map UInt16.to_int
       [ colour.color.red; colour.color.green; colour.color.blue ]);
  let size = value "size" Attribute.as_size "absolute-size 2048" in
  check (pair int bool) "size" (2048, true) (size.size, size.absolute);
  let language = value "language" Attribute.as_language "language fr" in
  check string "language" "fr"
    (Language.to_string (present "language" language.value));
  let font = value "font" Attribute.as_font_desc "font-desc \"Serif 10\"" in
  check string "font" "Serif 10" (Font_description.to_string font.desc);
  let features =
    value "features" Attribute.as_font_features "font-features \"dlig=1\""
  in
  check string "features" "dlig=1" features.features;
  let shape = present "shape" (Attribute.as_shape (shape_attribute ())) in
  check int "ink" 4 shape.ink_rect.height;
  check int "logical" 7 shape.logical_rect.width

let test_attribute_of_another_type () =
  check bool "None" true
    (Option.is_none (Attribute.as_string (attribute "weight 700")))

let test_file_attribute () =
  let infos = File_info_list.new_ () in
  File_info_list.add infos "unix::mode" `UINT32 [ `COPY_WITH_FILE ];
  stress (fun () -> File_info_list.lookup infos "unix::mode");
  let info = File_info_list.lookup infos "unix::mode" in
  check string "name" "unix::mode" info.name;
  check bool "type" true (match info.type_ with `UINT32 -> true | _ -> false)

let () =
  (* GTK saves the recent files here. *)
  Unix.putenv "XDG_DATA_HOME" (Filename.temp_dir "ocgtk" "recent");
  let case name f = test_case name `Quick (require_gtk f) in
  let needs_new_pango f () =
    if can_convert_attributes () then f () else skip ()
  in
  let plain name f = test_case name `Quick f in
  run "Pointer records"
    [
      ( "conversion",
        [
          plain "strings survive a round trip" test_strings_survive_a_round_trip;
          plain "fields left out are NULL" test_fields_left_out_are_null;
          plain "unexpected NULL raises" test_unexpected_null_raises;
          case "references in a record" test_references_in_a_record;
        ] );
      ( "arguments",
        [ case "record" test_record_argument; case "array" test_array_argument ]
      );
      ( "results",
        [
          plain "attribute values" (needs_new_pango test_attribute_values);
          plain "attribute of another type"
            (needs_new_pango test_attribute_of_another_type);
          plain "file attribute" test_file_attribute;
        ] );
    ]
