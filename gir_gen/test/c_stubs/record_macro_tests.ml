(* Record converter tests: a record's _val macro checks the custom block through
   ml_gir_record_ptr_val, and its copy goes through the GType when it has one. *)

open Type_factory

(* Build a minimal value-like record: non-opaque, has a copy method, and has a
   glib:get-type so it qualifies as a registered boxed type. *)
let make_value_like_record () =
  let copy_method =
    make_gir_method ~method_name:"copy" ~c_identifier:"test_rgba_copy"
      ~return_type:
        (make_gir_type ~name:"TestRGBA" ~c_type:"TestRGBA*"
           ~transfer_ownership:TransferFull ())
      ()
  in
  make_gir_record ~record_name:"TestRGBA" ~c_type:"TestRGBA"
    ~glib_get_type:"test_rgba_get_type" ~opaque:false ~methods:[ copy_method ]
    ()

(* Generate the forward-declaration header fragment for a single value-like
   record and return the string for inspection. *)
let generate_forward_decls_for record =
  Gir_gen_lib.Generate.C_stub_record.generate_forward_decls
    ~ctx:(Helpers.create_test_context ())
    ~records:[ record ]

(* ========================================================================= *)
(* Test: value-like _val macro uses ml_gir_record_ptr_val *)
(* ========================================================================= *)

let test_value_like_record_val_macro_uses_ml_gir_record_ptr_val () =
  (* Arrange *)
  let record = make_value_like_record () in
  (* Act *)
  let output = generate_forward_decls_for record in
  Helpers.log_generated_c_code "value-like record forward decls" output;
  (* Assert: the _val macro must reference ml_gir_record_ptr_val.
     C_validation.extract_forward_decls only extracts declaration *names*, not
     macro bodies, so we use Helpers.string_contains here — this is an
     acknowledged exception for checking C preprocessor directive bodies, as
     documented in helpers.ml. *)
  Alcotest.(check bool)
    "value-like _val macro contains ml_gir_record_ptr_val" true
    (Helpers.string_contains output "ml_gir_record_ptr_val")

(* ========================================================================= *)
(* Test (negative): value-like _val macro does NOT use ext_of_val *)
(* ========================================================================= *)

let test_value_like_record_val_macro_does_not_emit_ext_of_val () =
  (* Arrange *)
  let record = make_value_like_record () in
  (* Act *)
  let output = generate_forward_decls_for record in
  Helpers.log_generated_c_code "value-like record forward decls (neg)" output;
  (* Assert: the legacy ext_of_val helper must not appear in any _val macro.
     Same justification as above — macro body content is not modelled by the
     C AST layer, so string search is the only mechanism available here. *)
  Alcotest.(check bool)
    "value-like _val macro does not contain ext_of_val" false
    (Helpers.string_contains output "ext_of_val")

(* ========================================================================= *)
(* Test: the forward decl name (TestRGBA_val) is still present *)
(* ========================================================================= *)

let test_value_like_record_val_declaration_name_present () =
  (* Arrange *)
  let record = make_value_like_record () in
  (* Act *)
  let output = generate_forward_decls_for record in
  (* Assert: macro name exists — uses the proper AST-level helper *)
  C_validation.assert_forward_decl_exists output "TestRGBA_val" ""

(* ========================================================================= *)
(* Test: value-like record with glib:get-type uses g_boxed_copy not _copy   *)
(* ========================================================================= *)

let generate_record_c_code_for record =
  let ctx = Helpers.create_test_context () in
  let buf = Buffer.create 1024 in
  Gir_gen_lib.Generate.C_stub_record.generate_record_converters ~ctx ~buf record;
  Buffer.contents buf

let test_value_like_record_copy_uses_g_boxed_copy () =
  let record = make_value_like_record () in
  let output = generate_record_c_code_for record in
  Helpers.log_generated_c_code "value-like record copy body" output;
  Alcotest.(check bool)
    "copy function calls g_boxed_copy" true
    (Helpers.string_contains output "g_boxed_copy")

let test_value_like_record_copy_does_not_call_type_specific_copy () =
  let record = make_value_like_record () in
  let output = generate_record_c_code_for record in
  Helpers.log_generated_c_code "value-like record copy body (neg)" output;
  Alcotest.(check bool)
    "copy function does not call test_rgba_copy directly" false
    (Helpers.string_contains output "test_rgba_copy")

(* ========================================================================= *)
(* Test: record without glib:get-type copies the bytes                       *)
(* ========================================================================= *)

let make_record_without_get_type () =
  let copy_method =
    make_gir_method ~method_name:"copy" ~c_identifier:"plain_rect_copy"
      ~return_type:
        (make_gir_type ~name:"PlainRect" ~c_type:"PlainRect*"
           ~transfer_ownership:TransferFull ())
      ()
  in
  make_gir_record ~record_name:"PlainRect" ~c_type:"PlainRect" ~opaque:false
    ~fields:[ make_gir_record_field ~field_name:"x" ~field_type:gint_type () ]
    ~methods:[ copy_method ] ()

let test_record_without_get_type_copies_bytes () =
  let record = make_record_without_get_type () in
  let output = generate_record_c_code_for record in
  Helpers.log_generated_c_code "record without get-type" output;
  Alcotest.(check bool)
    "record without glib:get-type copies its bytes" true
    (Helpers.string_contains output "ml_gir_record_dup")

(* ========================================================================= *)
(* Test Suite *)
(* ========================================================================= *)

let tests =
  [
    Alcotest.test_case "Value-like record _val macro uses ml_gir_record_ptr_val"
      `Quick test_value_like_record_val_macro_uses_ml_gir_record_ptr_val;
    Alcotest.test_case "Value-like record _val macro does not emit ext_of_val"
      `Quick test_value_like_record_val_macro_does_not_emit_ext_of_val;
    Alcotest.test_case "Value-like record _val forward declaration name present"
      `Quick test_value_like_record_val_declaration_name_present;
    Alcotest.test_case
      "Value-like record with glib:get-type uses g_boxed_copy in copy function"
      `Quick test_value_like_record_copy_uses_g_boxed_copy;
    Alcotest.test_case
      "Value-like record does not call type-specific copy function directly"
      `Quick test_value_like_record_copy_does_not_call_type_specific_copy;
    Alcotest.test_case "Record without glib:get-type copies the bytes" `Quick
      test_record_without_get_type_copies_bytes;
  ]
