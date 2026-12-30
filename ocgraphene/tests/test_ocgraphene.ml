(* Runtime tests for ocgraphene: records created through both layers and
   passed between them, enums by both paths, and the GC run while records are
   alive and after they are dropped. *)

open Ocgraphene

let point x y z = Point3_d.make ~x ~y ~z
let near = Alcotest.float 1e-6

let test_point () =
  let p = point 3.0 4.0 0.0 in
  Alcotest.check near "length" 5.0 (Point3_d.length p)

let test_raw_point () =
  let r = Raw.Point3_d.init 1.0 2.0 3.0 in
  Alcotest.check Alcotest.bool "layer 2 takes a Raw value" true
    (Point3_d.equal r (point 1.0 2.0 3.0));
  Alcotest.check near "dot" 14.0 (Raw.Point3_d.dot (point 1.0 2.0 3.0) r)

let test_box_from_points () =
  let lo = point 0.0 0.0 0.0 and hi = point 2.0 4.0 6.0 in
  let box = Box.init (Some lo) (Some hi) in
  Alcotest.check near "width" 2.0 (Box.get_width box);
  Alcotest.check Alcotest.bool "contains centre" true
    (Box.contains_point box (point 1.0 2.0 3.0));
  Alcotest.check Alcotest.bool "centre" true
    (Point3_d.equal (point 1.0 2.0 3.0) (Raw.Box.get_center box))

let test_float_arrays () =
  let components = [| 1.5; -2.25; 3.0; 0.0 |] in
  let vector = Vec4.init_from_float components in
  Alcotest.check near "read by C" (-2.25) (Vec4.get_y vector);
  Alcotest.check (Alcotest.array near) "built by C" components
    (Vec4.to_float vector)

let test_fixed_size_arrays () =
  let raises name message f =
    Alcotest.check_raises name (Invalid_argument message) (fun () ->
        ignore (f ()))
  in
  raises "too short"
    "graphene_matrix_init_from_float.v: expected 16 elements, got 15" (fun () ->
      Matrix.init_from_float (Array.make 15 0.0));
  raises "too long"
    "graphene_vec4_init_from_float.src: expected 4 elements, got 5" (fun () ->
      Vec4.init_from_float (Array.make 5 0.0));
  raises "empty" "graphene_vec4_init_from_float.src: expected 4 elements, got 0"
    (fun () -> Vec4.init_from_float [||]);
  let corner = [| 0.0; 0.0; 0.0 |] in
  raises "last of three"
    "graphene_triangle_init_from_float.c: expected 3 elements, got 2" (fun () ->
      Triangle.init_from_float corner corner [| 0.0; 0.0 |]);
  raises "records"
    "graphene_quad_init_from_points.points: expected 4 elements, got 1"
    (fun () -> Quad.init_from_points [| Point.make ~x:0.0 ~y:0.0 |])

let test_nested_records () =
  let origin = Point.make ~x:1.0 ~y:2.0 in
  let size = Size.make ~width:10.0 ~height:20.0 in
  let rect = Rect.make ~origin ~size in
  let moved = Rect.offset_r rect 5.0 6.0 in
  Alcotest.check near "x" 6.0 moved.origin.x;
  Alcotest.check near "y" 8.0 moved.origin.y;
  Alcotest.check near "height" 20.0 moved.size.height;
  Alcotest.check near "the argument is unchanged" 1.0 rect.origin.x

let test_enums_both_paths () =
  let e = Euler.init_with_order 10.0 20.0 30.0 `SXYZ in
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
    Box.init
      (Some (point f f f))
      (Some (point (f +. 1.0) (f +. 2.0) (f +. 3.0)))
  in
  let boxes = List.init 2000 make in
  Gc.full_major ();
  Gc.compact ();
  List.iteri
    (fun i box ->
      let f = float_of_int i in
      let inside = point (f +. 0.5) (f +. 1.0) (f +. 1.5) in
      if
        not
          (Box.contains_point box inside
          && Float.abs (Box.get_width box -. 1.0) < 1e-6)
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
          Alcotest.test_case "Float arrays" `Quick test_float_arrays;
          Alcotest.test_case "Fixed-size arrays" `Quick test_fixed_size_arrays;
          Alcotest.test_case "Nested records" `Quick test_nested_records;
          Alcotest.test_case "Enums and Ocgraphene_enums" `Quick
            test_enums_both_paths;
          Alcotest.test_case "GC with live and dropped objects" `Quick test_gc;
        ] );
    ]
