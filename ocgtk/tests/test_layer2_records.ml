(** Runtime tests for record modules in the main library: a record has one type
    in both layers, and the functions of [Text_iter] that involve objects take
    and return layer 2 objects. *)

open Alcotest
open Ocgtk

let require_gtk = Gtk_test_helpers.require_gtk
let text = "hello world"

let buffer_with_text () =
  let buffer = Text_buffer.new_ None in
  buffer#set_text text (String.length text);
  buffer

let iter_at buffer offset : Text_iter.t =
  Raw.Text_buffer.get_iter_at_offset buffer#as_text_buffer offset

let test_type_is_shared () =
  let iter = iter_at (buffer_with_text ()) 3 in
  check int "layer 2 function" 3 (Text_iter.get_offset iter);
  check int "layer 1 function on the same value" 3
    (Raw.Text_iter.get_offset iter)

let test_get_buffer_returns_object () =
  let buffer = buffer_with_text () in
  let from_iter = Text_iter.get_buffer (iter_at buffer 0) in
  check bool "same GtkTextBuffer" true
    (Gobject.same buffer#as_text_buffer from_iter#as_text_buffer);
  check int "usable as an object" (String.length text)
    (from_iter#get_char_count ())

let test_tags_are_objects () =
  let buffer = buffer_with_text () in
  let tag = Text_tag.new_ (Some "greeting") in
  check bool "tag added" true ((buffer#get_tag_table ())#add tag);
  buffer#apply_tag tag (iter_at buffer 0) (iter_at buffer 5);
  let inside = iter_at buffer 2 and outside = iter_at buffer 8 in
  check bool "has_tag inside" true (Text_iter.has_tag inside tag);
  check bool "has_tag outside" false (Text_iter.has_tag outside tag);
  check bool "starts_tag takes an optional object" true
    (Text_iter.starts_tag (iter_at buffer 0) (Some tag));
  check bool "and None" true (Text_iter.starts_tag (iter_at buffer 0) None);
  match Text_iter.get_tags inside with
  | [ found ] ->
      check bool "get_tags returns the tag" true
        (Gobject.same tag#as_text_tag found#as_text_tag)
  | tags -> failf "expected one tag, got %d" (List.length tags)

let test_absent_object_is_none () =
  let iter = iter_at (buffer_with_text ()) 0 in
  check bool "no child anchor" true
    (Option.is_none (Text_iter.get_child_anchor iter));
  check int "no marks" 0
    (List.length (Text_iter.get_marks (iter_at (buffer_with_text ()) 4)))

let () =
  run "Layer 2 records"
    [
      ( "Text_iter",
        [
          test_case "one type in both layers" `Quick
            (require_gtk test_type_is_shared);
          test_case "get_buffer returns a layer 2 object" `Quick
            (require_gtk test_get_buffer_returns_object);
          test_case "tags are layer 2 objects" `Quick
            (require_gtk test_tags_are_objects);
          test_case "an absent object is None" `Quick
            (require_gtk test_absent_object_is_none);
        ] );
    ]
