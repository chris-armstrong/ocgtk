(** Iterators that GTK passes to a signal handler.

    The handler works on GTK's own [Text_iter] or [Tree_iter], not on a copy.
    These tests check that GTK sees the handler's changes, that using the
    iterator raises [Failure] once the handler has returned, and that a copy of
    it stays usable. *)

open Alcotest
module Raw = Ocgtk.Raw
module Text_buffer = Raw.Text_buffer
module Text_iter = Raw.Text_iter
module Tree_iter = Raw.Tree_iter
module Tree_model = Raw.Tree_model
module Tree_path = Raw.Tree_path
module Closure = Gobject.Closure

let require_gtk = Gtk_test_helpers.require_gtk
let references = Gobject.get_ref_count

let collect () =
  Gc.full_major ();
  Gc.full_major ()

let new_buffer text =
  let buffer = Text_buffer.new_ None in
  Text_buffer.set_text buffer text;
  buffer

let text_of buffer =
  Text_buffer.get_text buffer
    (Text_buffer.get_start_iter buffer)
    (Text_buffer.get_end_iter buffer)
    true

let insert buffer offset text =
  Text_buffer.insert buffer (Text_buffer.get_iter_at_offset buffer offset) text

let check_expired name use =
  match use () with
  | _ -> failf "%s: expected Failure" name
  | exception Failure message ->
      check bool name true (String.starts_with ~prefix:"this record" message)

(* Inserts "new" at offset 2 of [buffer]. This emits [insert-text], and [make] is
   called with the iterator that the handler gets. Returns what [make] returned. *)
let from_handler buffer make =
  let made = ref None in
  let id =
    Text_buffer.on_insert_text buffer ~callback:(fun ~location ~text:_ ~len:_ ->
        made := Some (make location))
  in
  insert buffer 2 "new";
  Gobject.Signal.disconnect buffer id;
  Gtk_test_helpers.present "result of the handler" !made

(* ========== In the handler ========== *)

let test_arguments () =
  let seen = ref [] in
  let buffer = new_buffer "abcd" in
  let record ~location ~text ~len =
    seen := (Text_iter.get_offset location, text, len) :: !seen
  in
  ignore (Text_buffer.on_insert_text buffer ~callback:record);
  ignore (Text_buffer.on_insert_text buffer ~after:true ~callback:record);
  insert buffer 2 "new";
  check
    (list (triple int string int))
    "before and after the default handler"
    [ (2, "new", 3); (5, "new", 3) ]
    (List.rev !seen)

(* The handler inserts "<" at [location]. GTK then moves [location] past the "<",
   and no other iterator of this buffer can be used any more. After the handler,
   GTK inserts "new" at its own iterator. That only works if the handler was given
   that same iterator, and not a copy. *)
let test_emitter_sees_changes () =
  let buffer = new_buffer "abcd" in
  let nested = ref false in
  ignore
    (Text_buffer.on_insert_text buffer
       ~callback:(fun ~location ~text:_ ~len:_ ->
         if not !nested then begin
           nested := true;
           Text_buffer.insert buffer location "<";
           Gc.compact ();
           ignore (Text_iter.forward_char location)
         end));
  insert buffer 2 "new";
  check string "text" "ab<cnewd" (text_of buffer)

let test_layer2 () =
  let buffer = Ocgtk.Text_buffer.new_ None in
  buffer#set_text "abcd";
  let deleted = ref "" in
  ignore
    (buffer#on_delete_range
       ~callback:(fun ~start ~end_ ->
         deleted := Ocgtk.Text_iter.get_text start end_)
       ());
  let iter = Text_buffer.get_iter_at_offset buffer#as_text_buffer in
  buffer#delete (iter 1) (iter 3);
  check string "deleted" "bc" !deleted

(* ========== After the handler ========== *)

let test_expires () =
  let buffer = new_buffer "abcd" in
  let iter = from_handler buffer Fun.id in
  let valid = Text_buffer.get_start_iter buffer in
  check_expired "as the instance" (fun () -> Text_iter.get_offset iter);
  check_expired "as an argument" (fun () -> Text_iter.compare valid iter);
  check_expired "copied" (fun () -> ignore (Text_iter.copy iter));
  check_expired "as the source" (fun () -> Text_iter.assign valid iter);
  check_expired "in a GValue" (fun () ->
      Gobject.Value.set_boxed (Gobject.Value.create (Text_iter.gtype ())) iter);
  collect ()

let test_expires_after_an_exception () =
  let buffer = new_buffer "abcd" in
  let kept = ref None in
  ignore
    (Text_buffer.on_insert_text buffer
       ~callback:(fun ~location ~text:_ ~len:_ ->
         kept := Some location;
         failwith "expected by the test"));
  insert buffer 2 "new";
  check string "the default handler ran" "abnewcd" (text_of buffer);
  let iter = Gtk_test_helpers.present "iterator" !kept in
  check_expired "iterator" (fun () -> Text_iter.get_offset iter)

(* An exception in a handler is only logged, so a failed check there wouldn't fail
   the test. The handler stores what it saw, and the checks run afterwards. *)
let test_closure_arguments () =
  let buffer = new_buffer "abcd" in
  let kept = ref None in
  let borrow argv pos : Text_iter.t = Closure.borrow_record argv ~pos in
  let offset argv pos =
    match Text_iter.get_offset (borrow argv pos) with
    | offset -> Some offset
    | exception Invalid_argument _ -> None
  in
  let callback argv =
    kept := Some (argv, List.map (offset argv) [ 1; 1; 2; 3; 4 ])
  in
  ignore
    (Gobject.Signal.connect buffer ~name:"insert-text" ~after:false
       ~callback:(Closure.create callback));
  insert buffer 2 "new";
  let argv, offsets = Gtk_test_helpers.present "arguments" !kept in
  check
    (list (option int))
    "the iterator twice, a string, an integer, out of bounds"
    [ Some 2; Some 2; None; None; None ]
    offsets;
  check_raises "after the handler"
    (Failure "closure argument: the signal handler has returned") (fun () ->
      ignore (borrow argv 1))

(* ========== Copies and assigned iterators ========== *)

let[@inline never] copied () = from_handler (new_buffer "abcd") Text_iter.copy

let[@inline never] assigned () =
  from_handler (new_buffer "abcd") (fun location ->
      let iter = Text_buffer.get_start_iter (new_buffer "other") in
      Text_iter.assign iter location;
      iter)

(* Each iterator from [make] is the only thing that keeps its buffer from being
   freed. The text has changed since the iterator was made, so GTK no longer
   accepts its position. We can still give it a new position, which shows that the
   iterator itself is intact. *)
let test_keeps_buffer make () =
  let iters = List.init 20 (fun _ -> make ()) in
  collect ();
  ignore (Sys.opaque_identity (List.init 50 (fun _ -> new_buffer "other")));
  let fresh = Text_buffer.get_start_iter (new_buffer "fresh") in
  List.iter (fun iter -> Text_iter.assign iter fresh) iters;
  List.iter (fun iter -> check int "offset" 0 (Text_iter.get_offset iter)) iters

let check_buffer_references make () =
  let buffer = new_buffer "abcd" in
  let before = references buffer in
  let iter = make buffer in
  collect ();
  check int "one more reference" (before + 1) (references buffer);
  ignore (Sys.opaque_identity iter)

let copy_in_handler buffer = from_handler buffer Text_iter.copy

let assign_in_handler buffer =
  from_handler buffer (fun location ->
      let iter = Text_buffer.get_start_iter (new_buffer "other") in
      Text_iter.assign iter location;
      iter)

let copy_of_invalid buffer =
  let iter = Text_buffer.get_start_iter buffer in
  insert buffer 2 "new";
  Text_iter.copy iter

let test_copy_is_independent () =
  let iter = Text_buffer.get_start_iter (new_buffer "abcd") in
  let copy = Text_iter.copy iter in
  ignore (Text_iter.forward_chars copy 3);
  check (pair int int) "offsets" (0, 3)
    (Text_iter.get_offset iter, Text_iter.get_offset copy)

(* ========== Tree_iter ========== *)

let path_of model iter =
  Tree_model.get_path model iter
  |> Tree_path.to_string
  |> Gtk_test_helpers.present "path"

let test_tree_model () =
  let store = Raw.List_store.newv [| Gobject.Type.string |] in
  let model = Tree_model.from_gobject store in
  let rows = ref [] in
  ignore
    (Tree_model.on_row_inserted model ~callback:(fun ~path ~iter ->
         rows := (path, iter, path_of model iter, Tree_iter.copy iter) :: !rows));
  ignore (Raw.List_store.append store);
  ignore (Raw.List_store.append store);
  collect ();
  check int "rows" 2 (List.length !rows);
  List.iteri
    (fun index (path, iter, path_in_handler, copy) ->
      let position = string_of_int index in
      check string "in the handler" position path_in_handler;
      check (option string) "path" (Some position) (Tree_path.to_string path);
      check_expired "iterator" (fun () -> path_of model iter);
      check string "copy" position (path_of model copy))
    (List.rev !rows)

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "Lent records"
    [
      ( "In the handler",
        [
          case "arguments" test_arguments;
          case "the emitter sees changes" test_emitter_sees_changes;
          case "layer 2" test_layer2;
        ] );
      ( "After the handler",
        [
          case "expires" test_expires;
          case "expires after an exception" test_expires_after_an_exception;
          case "closure arguments" test_closure_arguments;
        ] );
      ( "Kept buffer",
        [
          case "copy outlives it" (test_keeps_buffer copied);
          case "assigned iterator outlives it" (test_keeps_buffer assigned);
          case "copy" (check_buffer_references copy_in_handler);
          case "assigned iterator" (check_buffer_references assign_in_handler);
          case "copy of an invalid iterator"
            (check_buffer_references copy_of_invalid);
          case "a copy is independent" test_copy_is_independent;
        ] );
      ("Tree_iter", [ case "row-inserted" test_tree_model ]);
    ]
