(** Tests that a string from C is freed once OCaml has its own copy. *)

open Alcotest
module Raw = Ocgtk.Raw

let require_gtk = Gtk_test_helpers.require_gtk
let size = 1024 * 1024
let calls = 200
let text = String.make size 'x'

(* The memory that the program uses, in bytes. Only Linux has this file. *)
let resident_memory () =
  let page_size = 4096 in
  match In_channel.with_open_text "/proc/self/statm" In_channel.input_all with
  | statm -> (
      match String.split_on_char ' ' statm with
      | _ :: resident :: _ ->
          int_of_string_opt resident |> Option.map (fun n -> n * page_size)
      | [] | [ _ ] -> None)
  | exception Sys_error _ -> None

(* Every call gets a string of 1 MiB from C. Without a leak, the memory in use
   doesn't depend on the number of calls. *)
let check_freed get_length =
  let call () = check int "length" size (get_length ()) in
  call ();
  Gc.compact ();
  let before = resident_memory () in
  for _ = 1 to calls do
    call ()
  done;
  Gc.compact ();
  match (before, resident_memory ()) with
  | Some before, Some after ->
      let limit = calls * size / 4 in
      check bool "memory is freed" true (after - before < limit)
  | None, _ | _, None -> ()

let test_string () =
  let buffer = Raw.Text_buffer.new_ None in
  Raw.Text_buffer.set_text buffer text;
  let first = Raw.Text_buffer.get_start_iter buffer in
  let last = Raw.Text_buffer.get_end_iter buffer in
  check_freed (fun () ->
      String.length (Raw.Text_buffer.get_text buffer first last false))

let test_optional_string () =
  let entry = Raw.Entry.new_ () in
  let tooltip () = Raw.Entry.get_icon_tooltip_text entry `PRIMARY in
  check (option string) "not set" None (tooltip ());
  Raw.Entry.set_icon_tooltip_text entry `PRIMARY (Some text);
  check_freed (fun () -> Option.fold ~none:0 ~some:String.length (tooltip ()))

let () =
  let case name f = test_case name `Quick (require_gtk f) in
  run "String results"
    [
      ( "The string from C is freed",
        [
          case "string" test_string; case "optional string" test_optional_string;
        ] );
    ]
