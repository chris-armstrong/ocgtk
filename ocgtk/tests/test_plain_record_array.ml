(** Arrays of plain (non-boxed) records returned by value.

    [Print_settings.get_page_ranges] returns an array of [GtkPageRange] structs,
    a plain record with no [glib:get-type]. The structs live inside the array,
    which the stub frees, so each OCaml element must be a copy: wrapping a
    pointer into the array makes its finaliser free memory that was never
    allocated on its own. [Page_range.t] has no field accessors, so the tests
    only check the array length and that finalisation survives. *)

open Alcotest
open Ocgtk

let make_settings () =
  let s = Raw.Print_settings.new_ () in
  (* "page-ranges" is a comma-separated list of from-to pairs (0-based). *)
  Raw.Print_settings.set s "page-ranges" (Some "0-2,4-6,9-9");
  s

let test_get_page_ranges_length () =
  let ranges, n = Raw.Print_settings.get_page_ranges (make_settings ()) in
  check int "n_ranges" 3 n;
  check int "array length" 3 (Array.length ranges)

let test_page_ranges_survive_gc () =
  (let ranges, _ = Raw.Print_settings.get_page_ranges (make_settings ()) in
   ignore (Sys.opaque_identity ranges));
  (* Drop the elements, then run their finalisers. *)
  Gc.full_major ();
  Gc.full_major ();
  (* Churn the allocator so a stale pointer is more likely to be noticed. *)
  for _ = 1 to 100 do
    ignore (Sys.opaque_identity (Bytes.create 64))
  done;
  Gc.full_major ();
  check pass "finalizers ran without crashing" () ()

let () =
  run "Plain record arrays"
    [
      ( "Print_settings.get_page_ranges",
        [
          test_case "returns 3 ranges" `Quick test_get_page_ranges_length;
          test_case "survives GC of elements" `Quick test_page_ranges_survive_gc;
        ] );
    ]
