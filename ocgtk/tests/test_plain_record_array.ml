(** Arrays of plain (non-boxed) records returned by value.

    [Print_settings.get_page_ranges] returns an array of [GtkPageRange] structs,
    a plain record with no [glib:get-type]. The structs live inside the array,
    which the stub frees, so each OCaml element must hold a copy. *)

open Alcotest
open Ocgtk

let make_settings () =
  let s = Raw.Print_settings.new_ () in
  (* "page-ranges" is a comma-separated list of from-to pairs (0-based). *)
  Raw.Print_settings.set s "page-ranges" (Some "0-2,4-6,9-9");
  s

let pairs =
  Array.map (fun (range : Raw.Page_range.t) -> (range.start, range.end_))

let expected = [| (0, 2); (4, 6); (9, 9) |]
let check_pairs = check (array (pair int int))

let test_get_page_ranges () =
  let ranges, n = Raw.Print_settings.get_page_ranges (make_settings ()) in
  check int "n_ranges" 3 n;
  check_pairs "ranges" expected (pairs ranges)

let test_set_page_ranges () =
  let settings = Raw.Print_settings.new_ () in
  let ranges =
    Array.map (fun (start, end_) -> Raw.Page_range.make ~start ~end_) expected
  in
  Raw.Print_settings.set_page_ranges settings ranges (Array.length ranges);
  check_pairs "ranges" expected
    (pairs (fst (Raw.Print_settings.get_page_ranges settings)))

let test_page_ranges_survive_gc () =
  let ranges, _ = Raw.Print_settings.get_page_ranges (make_settings ()) in
  Gc.compact ();
  (* Reuse the memory the stub freed, so that a stale pointer reads something
     else. *)
  for _ = 1 to 100 do
    ignore (Sys.opaque_identity (Bytes.create 64))
  done;
  Gc.full_major ();
  check_pairs "ranges" expected (pairs ranges)

let () =
  run "Plain record arrays"
    [
      ( "Print_settings.get_page_ranges",
        [
          test_case "returns 3 ranges" `Quick test_get_page_ranges;
          test_case "set_page_ranges" `Quick test_set_page_ranges;
          test_case "survives GC of elements" `Quick test_page_ranges_survive_gc;
        ] );
    ]
