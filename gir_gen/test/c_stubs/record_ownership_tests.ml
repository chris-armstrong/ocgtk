(* Record ownership tests: the converter a stub uses for a record follows from
   who owns the pointer, and a stub that cannot get it right is not generated. *)

open Gir_gen_lib.Types
open Type_factory
module Ownership = Gir_gen_lib.Record_ownership

let boxed_record =
  make_gir_record ~record_name:"Boxed" ~c_type:"GtkBoxed"
    ~glib_get_type:"gtk_boxed_get_type" ()

let plain_data_record =
  make_gir_record ~record_name:"Plain" ~c_type:"GtkPlain"
    ~fields:[ make_gir_record_field ~field_name:"x" ~field_type:gint_type () ]
    ()

let pointer_record =
  make_gir_record ~record_name:"Pointers" ~c_type:"GtkPointers"
    ~fields:
      [
        make_gir_record_field ~field_name:"data"
          ~field_type:(make_gir_type ~name:"gpointer" ~c_type:"gpointer" ())
          ();
      ]
    ()

let c_owned_record =
  make_gir_record ~record_name:"Static" ~c_type:"GtkStatic" ~opaque:true ()

let ctx =
  {
    (Helpers.create_test_context ()) with
    records =
      [ boxed_record; plain_data_record; pointer_record; c_owned_record ];
  }

let pointer_to ?nullable ?(transfer_ownership = TransferNone)
    (record : gir_record) =
  make_gir_type ~name:record.record_name ~c_type:(record.c_type ^ "*") ?nullable
    ~transfer_ownership ()

let method_of ?(return_type = void_type) ?parameters ?instance_transfer () =
  make_gir_method ~method_name:"act" ~c_identifier:"gtk_boxed_act" ~return_type
    ?parameters ?instance_transfer ()

let stub_of meth =
  let c_code =
    Gir_gen_lib.Generate.C_stub_method.generate_c_method ~ctx ~c_type:"GtkBoxed"
      meth "Boxed"
  in
  Helpers.log_generated_c_code "record ownership" c_code;
  Helpers.assert_some_value "ml_gtk_boxed_act"
    (C_ast.find_function (C_parser.parse_c_code c_code) "ml_gtk_boxed_act")

let check_calls meth expectations =
  let stub = stub_of meth in
  List.iter
    (fun (converter, expected) ->
      Alcotest.(check bool)
        converter expected
        (C_validation.calls_c_function stub converter))
    expectations

let check_return_converter ~return_type expected =
  Alcotest.(check bool)
    expected true
    (C_validation.uses_correct_return_macro
       (stub_of (method_of ~return_type ()))
       expected)

let test_return_converter_follows_transfer () =
  let full = TransferFull in
  check_return_converter ~return_type:(pointer_to boxed_record)
    "GtkBoxed_copy_to_ml";
  check_return_converter
    ~return_type:(pointer_to ~transfer_ownership:full boxed_record)
    "GtkBoxed_adopt_to_ml";
  check_return_converter
    ~return_type:(pointer_to ~nullable:true boxed_record)
    "GtkBoxed_copy_to_ml";
  check_return_converter
    ~return_type:(pointer_to plain_data_record)
    "GtkPlain_copy_to_ml";
  check_return_converter
    ~return_type:(pointer_to ~transfer_ownership:full pointer_record)
    "GtkPointers_adopt_to_ml";
  check_return_converter
    ~return_type:(pointer_to c_owned_record)
    "GtkStatic_static_to_ml"

let test_consuming_method_gets_a_copy_of_self () =
  check_calls
    (method_of ~instance_transfer:TransferFull ())
    [ ("GtkBoxed_copy_from_ml", true); ("GtkBoxed_val", false) ];
  check_calls (method_of ())
    [ ("GtkBoxed_copy_from_ml", false); ("GtkBoxed_val", true) ]

let test_consumed_parameter_gets_a_copy () =
  let with_param transfer_ownership =
    method_of
      ~parameters:
        [
          make_gir_param ~param_name:"plain"
            ~param_type:(pointer_to ~transfer_ownership plain_data_record)
            ();
        ]
      ()
  in
  check_calls (with_param TransferFull)
    [ ("GtkPlain_copy_from_ml", true); ("GtkPlain_val", false) ];
  check_calls (with_param TransferNone)
    [ ("GtkPlain_copy_from_ml", false); ("GtkPlain_val", true) ]

(* The stub copies the argument into a struct of its own, so transfer full on
   the parameter must not cause a second, leaked copy. The result is read back
   through the pointer to that struct, not through the pointer's address. *)
let test_inout_record_reads_back_the_struct () =
  let stub =
    stub_of
      (method_of
         ~parameters:
           [
             make_gir_param ~param_name:"plain" ~direction:InOut
               ~param_type:
                 (pointer_to ~transfer_ownership:TransferFull plain_data_record)
               ();
           ]
         ())
  in
  Alcotest.(check bool)
    "argument is not copied to the heap" false
    (C_validation.calls_c_function stub "GtkPlain_copy_from_ml");
  match C_ast.return_expr stub with
  | Some
      (C_ast.Macro
         ("CAMLreturn", [ Call ("GtkPlain_copy_to_ml", [ Var "inout1" ]) ]))
  | Some (Call ("GtkPlain_copy_to_ml", [ Var "inout1" ])) ->
      ()
  | Some _ | None ->
      Alcotest.fail "expected a copy of the struct inout1 points to"

let element_converter ~xfer record =
  Gir_gen_lib.C_stub_list_conv.element_converter_name ~ctx ~xfer
    (pointer_to record)
  |> Helpers.assert_some_value "element converter"

let test_list_elements_follow_transfer () =
  let check_converter label expected actual =
    Alcotest.(check string) label (expected ^ "((GtkBoxed*)_tmp->data)") actual
  in
  check_converter "full" "GtkBoxed_adopt_to_ml"
    (element_converter ~xfer:TransferFull boxed_record);
  check_converter "container" "GtkBoxed_copy_to_ml"
    (element_converter ~xfer:TransferContainer boxed_record);
  check_converter "none" "GtkBoxed_copy_to_ml"
    (element_converter ~xfer:TransferNone boxed_record)

let test_borrowed_gobject_elements_are_referenced () =
  let widget = make_gir_type ~name:"Widget" ~c_type:"GtkWidget*" () in
  let convert xfer =
    Gir_gen_lib.C_stub_list_conv.element_converter_name ~ctx ~xfer widget
    |> Helpers.assert_some_value "element converter"
  in
  Alcotest.(check string)
    "container" "Val_GtkWidget(g_object_ref((GtkWidget*)_tmp->data))"
    (convert TransferContainer);
  Alcotest.(check string)
    "full" "Val_GtkWidget((GtkWidget*)_tmp->data)" (convert TransferFull)

let array_of ~transfer_ownership element_type =
  make_gir_type ~name:"array" ~c_type:"GtkPlain*" ~transfer_ownership
    ~array:(make_gir_array ~fixed_size:2 ~element_type ())
    ()

(* The structs live inside the C array, which the stub frees. *)
let test_embedded_array_elements_are_always_copied () =
  let element = make_gir_type ~name:"Plain" ~c_type:"GtkPlain" () in
  List.iter
    (fun transfer_ownership ->
      check_calls
        (method_of ~return_type:(array_of ~transfer_ownership element) ())
        [ ("GtkPlain_copy_to_ml", true); ("GtkPlain_adopt_to_ml", false) ])
    [ TransferNone; TransferContainer; TransferFull ]

let is_skipped meth =
  Gir_gen_lib.Generate.Filtering.should_skip_method_binding ~ctx
    ~entity_kind:Gir_gen_lib.Generate.Filtering.Record meth

let test_borrowed_uncopyable_record_is_not_generated () =
  let check label expected return_type =
    Alcotest.(check bool)
      label expected
      (is_skipped (method_of ~return_type ()))
  in
  check "borrowed struct with pointers" true (pointer_to pointer_record);
  check "owned struct with pointers" false
    (pointer_to ~transfer_ownership:TransferFull pointer_record);
  check "borrowed plain data" false (pointer_to plain_data_record);
  check "borrowed boxed" false (pointer_to boxed_record);
  check "array of structs with pointers" true
    (array_of ~transfer_ownership:TransferFull
       (make_gir_type ~name:"Pointers" ~c_type:"GtkPointers" ()))

let test_destroy_is_a_record_destructor () =
  let destroy =
    make_gir_method ~method_name:"destroy" ~c_identifier:"gtk_boxed_destroy"
      ~return_type:void_type ()
  in
  Alcotest.(check bool) "record destroy is skipped" true (is_skipped destroy);
  Alcotest.(check bool)
    "class destroy is kept" false
    (Gir_gen_lib.Generate.Filtering.should_skip_method_binding ~ctx
       ~entity_kind:Gir_gen_lib.Generate.Filtering.Class destroy)

let test_is_plain_data () =
  let record_with field_type =
    make_gir_record ~record_name:"Outer" ~c_type:"GtkOuter"
      ~fields:[ make_gir_record_field ~field_name:"f" ?field_type () ]
      ()
  in
  let check label expected field_type =
    Alcotest.(check bool)
      label expected
      (Ownership.is_plain_data ~ctx (record_with field_type))
  in
  let embedded name = make_gir_type ~name ~c_type:("Gtk" ^ name) () in
  check "number" true (Some gint_type);
  check "nested plain data" true (Some (embedded "Plain"));
  check "nested struct with pointers" false (Some (embedded "Pointers"));
  check "pointer to plain data" false (Some (pointer_to plain_data_record));
  check "unresolved type" false (Some (embedded "Unknown"));
  check "callback field" false None;
  check "fixed array" true
    (Some
       (make_gir_type ~name:"array"
          ~array:(make_gir_array ~fixed_size:4 ~element_type:gint_type ())
          ()));
  check "unsized array" false
    (Some
       (make_gir_type ~name:"array"
          ~array:(make_gir_array ~element_type:gint_type ())
          ()));
  Alcotest.(check bool)
    "no described fields" false
    (Ownership.is_plain_data ~ctx (make_gir_record ()))

let tests =
  [
    Alcotest.test_case "Return converter follows the transfer" `Quick
      test_return_converter_follows_transfer;
    Alcotest.test_case "Method consuming its instance gets a copy" `Quick
      test_consuming_method_gets_a_copy_of_self;
    Alcotest.test_case "Consumed parameter gets a copy" `Quick
      test_consumed_parameter_gets_a_copy;
    Alcotest.test_case "Inout record reads back the struct" `Quick
      test_inout_record_reads_back_the_struct;
    Alcotest.test_case "List elements follow the transfer" `Quick
      test_list_elements_follow_transfer;
    Alcotest.test_case "Borrowed GObject elements are referenced" `Quick
      test_borrowed_gobject_elements_are_referenced;
    Alcotest.test_case "Embedded array elements are always copied" `Quick
      test_embedded_array_elements_are_always_copied;
    Alcotest.test_case "Borrowed record that cannot be copied is not generated"
      `Quick test_borrowed_uncopyable_record_is_not_generated;
    Alcotest.test_case "Record destroy method is not generated" `Quick
      test_destroy_is_a_record_destructor;
    Alcotest.test_case "Plain data holds no pointers" `Quick test_is_plain_data;
  ]
