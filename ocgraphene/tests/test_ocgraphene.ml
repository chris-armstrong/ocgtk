(* Runtime tests for ocgraphene: records created through both layers and
   passed between them, enums by both paths, and the GC run while records are
   alive and after they are dropped. *)

open Ocgraphene

let point x y z = Point3_d.init (Point3_d.alloc ()) x y z
let near = Alcotest.float 1e-6

let test_point () =
  let p = point 3.0 4.0 0.0 in
  Alcotest.check near "length" 5.0 (Point3_d.length p)

let test_raw_point () =
  let r = Raw.Point3_d.init (Raw.Point3_d.alloc ()) 1.0 2.0 3.0 in
  Alcotest.check Alcotest.bool "layer 2 takes a Raw value" true
    (Point3_d.equal r (point 1.0 2.0 3.0));
  Alcotest.check near "dot" 14.0 (Raw.Point3_d.dot (point 1.0 2.0 3.0) r)

(* Box from two Point3_d values. [init] changes the box in place and returns a
   copy of it. *)
let test_box_from_points () =
  let lo = point 0.0 0.0 0.0 and hi = point 2.0 4.0 6.0 in
  let box = Box.alloc () in
  let copy = Box.init box (Some lo) (Some hi) in
  Alcotest.check near "width" 2.0 (Box.get_width box);
  Alcotest.check near "width of the copy" 2.0 (Box.get_width copy);
  Alcotest.check Alcotest.bool "copy contains centre" true
    (Box.contains_point copy (point 1.0 2.0 3.0));
  Alcotest.check Alcotest.bool "centre" true
    (Point3_d.equal (point 1.0 2.0 3.0) (Raw.Box.get_center box))

let test_enums_both_paths () =
  let e = Euler.alloc () in
  ignore (Euler.init_with_order e 10.0 20.0 30.0 `SXYZ);
  let order : Enums.eulerorder = Euler.get_order e in
  let order' : Ocgraphene_enums.eulerorder = order in
  Alcotest.check Alcotest.int "same type by both paths"
    (Ocgraphene_enums.eulerorder_to_int `SXYZ)
    (Enums.eulerorder_to_int order')

(* Many boxes alive across full major collections and a compaction: their
   values must survive, and dropping them must let the finalisers run without
   crashing. *)
let test_gc () =
  let make i =
    let f = float_of_int i in
    let box = Box.alloc () in
    let copy =
      Box.init box
        (Some (point f f f))
        (Some (point (f +. 1.0) (f +. 2.0) (f +. 3.0)))
    in
    (box, copy)
  in
  let boxes = List.init 2000 make in
  Gc.full_major ();
  Gc.compact ();
  List.iteri
    (fun i (box, copy) ->
      let f = float_of_int i in
      let inside = point (f +. 0.5) (f +. 1.0) (f +. 1.5) in
      if
        not
          (Box.contains_point box inside
          && Box.contains_point copy inside
          && Float.abs (Box.get_width copy -. 1.0) < 1e-6)
      then Alcotest.failf "box %d changed after GC" i)
    boxes;
  Alcotest.check Alcotest.int "all alive" 2000 (List.length boxes);
  ignore (Sys.opaque_identity boxes);
  Gc.full_major ();
  Gc.compact ();
  Gc.full_major ()

let () =
  Alcotest.run "ocgraphene"
    [
      ( "layout",
        [
          Alcotest.test_case "Point3_d" `Quick test_point;
          Alcotest.test_case "Raw.Point3_d is Point3_d" `Quick test_raw_point;
          Alcotest.test_case "Box from Point3_ds, centre via Raw" `Quick
            test_box_from_points;
          Alcotest.test_case "Enums and Ocgraphene_enums" `Quick
            test_enums_both_paths;
          Alcotest.test_case "GC with live and dropped objects" `Quick test_gc;
        ] );
    ]
