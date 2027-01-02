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

let bytes ?transfer_ownership () =
  make_gir_type ~name:"GLib.Bytes" ~c_type:"GBytes*" ?transfer_ownership ()

let error ?transfer_ownership () =
  make_gir_type ~name:"GLib.Error" ~c_type:"GError*" ?transfer_ownership ()

let with_param param_type =
  method_of ~parameters:[ make_gir_param ~param_name:"p" ~param_type () ] ()

let test_bytes_follow_the_transfer () =
  let full = TransferFull in
  check_calls
    (with_param (bytes ()))
    [ ("GBytes_val", true); ("GBytes_ref_of_val", false) ];
  check_calls
    (with_param (bytes ~transfer_ownership:full ()))
    [ ("GBytes_val", false); ("GBytes_ref_of_val", true) ];
  let check_reference expected return_type =
    let code =
      Gir_gen_lib.Generate.C_stub_method.generate_c_method ~ctx
        ~c_type:"GtkBoxed"
        (method_of ~return_type ())
        "Boxed"
    in
    (* The C parser doesn't read an if statement on one line. *)
    Alcotest.(check bool)
      "references the result" expected
      (Helpers.string_contains code "g_bytes_ref(result);")
  in
  check_reference true (bytes ());
  check_reference false (bytes ~transfer_ownership:full ())

let test_errors_follow_the_transfer () =
  let full = TransferFull in
  check_calls
    (with_param (error ()))
    [ ("GError_val", true); ("GError_copy_from_ml", false) ];
  check_calls
    (with_param (error ~transfer_ownership:full ()))
    [ ("GError_val", false); ("GError_copy_from_ml", true) ];
  check_return_converter ~return_type:(error ()) "Val_GError";
  check_return_converter
    ~return_type:(error ~transfer_ownership:full ())
    "GError_adopt_to_ml"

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
    "container" "Val_GtkWidget(ml_object_ref((GtkWidget*)_tmp->data))"
    (convert TransferContainer);
  Alcotest.(check string)
    "full" "Val_GtkWidget((GtkWidget*)_tmp->data)" (convert TransferFull)

let widget_type ?(transfer_ownership = TransferNone) ?nullable () =
  make_gir_type ~name:"Widget" ~c_type:"GtkWidget*" ~transfer_ownership
    ?nullable ()

let consuming param_type =
  Gir_gen_lib.Generate.C_stub_method.generate_c_method ~ctx ~c_type:"GtkBoxed"
    (method_of
       ~parameters:[ make_gir_param ~param_name:"widget" ~param_type () ]
       ())
    "Boxed"

let test_consumed_object_is_referenced () =
  let transfer_ownership = TransferFull in
  Helpers.check_contains
    (consuming (widget_type ~transfer_ownership ()))
    [ "gtk_boxed_act(GtkBoxed_val(self), ml_object_ref_of_val(arg1))" ];
  Helpers.check_contains
    (consuming (widget_type ~transfer_ownership ~nullable:true ()))
    [ "Option_val(arg1, ml_object_ref_of_val, NULL)" ];
  Helpers.check_contains
    (consuming (widget_type ()))
    [ "gtk_boxed_act(GtkBoxed_val(self), GtkWidget_val(arg1))" ];
  let array transfer_ownership =
    make_gir_type ~name:"array" ~c_type:"GtkWidget**" ~transfer_ownership
      ~array:(make_gir_array ~element_type:(widget_type ()) ())
      ()
  in
  Helpers.check_contains
    (consuming (array TransferFull))
    [ "[i] = ml_object_ref_of_val(Field(arg1, i))" ];
  Helpers.check_contains
    (consuming (array TransferContainer))
    [ "[i] = GtkWidget_val(Field(arg1, i))" ]

let test_consumed_instance_is_referenced () =
  let stub instance_transfer =
    Gir_gen_lib.Generate.C_stub_method.generate_c_method ~ctx
      ~c_type:"GtkWidget"
      (method_of ~instance_transfer ())
      "Widget"
  in
  Helpers.check_contains (stub TransferFull)
    [ "gtk_boxed_act(ml_object_ref_of_val(self))" ];
  Helpers.check_contains (stub TransferNone)
    [ "gtk_boxed_act(GtkWidget_val(self))" ]

(* A nullable object becomes an option even if its C type is [gpointer], which
   doesn't look like a pointer to the generator. *)
let test_untyped_object_may_be_null () =
  Helpers.check_contains
    (consuming
       (make_gir_type ~name:"GObject.Object" ~c_type:"gpointer" ~nullable:true
          ()))
    [ "Option_val(arg1, GObject_ext_of_val, NULL)" ]

(* OCaml copies a string, so a copy that C made for the caller has to be freed. *)
let test_owned_string_is_freed () =
  let stub ~c_type ~nullable transfer_ownership =
    Gir_gen_lib.Generate.C_stub_method.generate_c_method ~ctx
      ~c_type:"GtkWidget"
      (make_gir_method ~method_name:"get_name" ~c_identifier:"gtk_get_name"
         ~return_type:
           (make_gir_type ~name:"utf8" ~c_type ~nullable ~transfer_ownership ())
         ())
      "Widget"
  in
  List.iter
    (fun (c_type, nullable, transfer, expected) ->
      Helpers.check_contains (stub ~c_type ~nullable transfer) [ expected ])
    [
      ("char*", false, TransferFull, "copy_string_g_free(result)");
      ("char*", true, TransferFull, "Val_option(result, copy_string_g_free)");
      ("const char*", false, TransferNone, "caml_copy_string(result)");
      ("const char*", true, TransferNone, "Val_option_string(result)");
    ]

(* The stub frees the strings of an array itself, after converting them. *)
let test_string_element_is_not_freed () =
  let mapping =
    make_type_mapping ~ocaml_type:"string" ~c_type:"gchar*"
      ~c_to_ml:"caml_copy_string" ~ml_to_c:"String_val"
      ~transfer_strategy:Ts_string ()
  in
  Alcotest.(check string)
    "owned element" "caml_copy_string(s)"
    (Gir_gen_lib.Value_ownership.element_to_ml ~owned:true mapping "s")

let test_string_that_c_takes_over_is_copied () =
  let stub ~nullable transfer_ownership =
    Gir_gen_lib.Generate.C_stub_method.generate_c_method ~ctx
      ~c_type:"GtkWidget"
      (make_gir_method ~method_name:"set_name" ~c_identifier:"gtk_set_name"
         ~return_type:(make_gir_type ~name:"none" ~c_type:"void" ())
         ~parameters:
           [
             make_gir_param ~param_name:"name"
               ~param_type:
                 (make_gir_type ~name:"utf8" ~c_type:"char*" ~nullable
                    ~transfer_ownership ())
               ();
           ]
         ())
      "Widget"
  in
  List.iter
    (fun (nullable, transfer, expected) ->
      Helpers.check_contains (stub ~nullable transfer) [ expected ])
    [
      (false, TransferFull, "String_copy(arg1)");
      (true, TransferFull, "Option_val(arg1, String_copy, NULL)");
      (false, TransferNone, "String_val(arg1)");
      (true, TransferNone, "String_option_val(arg1)");
    ]

let test_constructor_follows_transfer () =
  let has_reference ctor_transfer =
    Gir_gen_lib.Generate.C_stub_constructor.generate_c_constructor ~ctx
      ~c_type:"GtkWidget" ~class_name:"Widget"
      (make_gir_constructor ~ctor_name:"new" ~c_identifier:"gtk_widget_new"
         ~ctor_transfer ())
    |> fun code ->
    Helpers.string_contains code "if (obj) ml_object_ref_sink(obj);"
  in
  List.iter
    (fun (label, transfer, expected) ->
      Alcotest.(check bool) label expected (has_reference transfer))
    [
      ("none", TransferNone, true);
      ("floating", TransferFloating, true);
      ("full", TransferFull, false);
    ]

let test_record_constructor_checks_for_null () =
  let constructor ?throws ~c_type ~class_name c_identifier =
    Gir_gen_lib.Generate.C_stub_constructor.generate_c_constructor ~ctx ~c_type
      ~class_name
      (make_gir_constructor ~ctor_name:"new" ~c_identifier ?throws
         ~ctor_transfer:TransferFull ())
  in
  let boxed = constructor ~c_type:"GtkBoxed" ~class_name:"Boxed" in
  Helpers.check_contains (boxed "gtk_boxed_new")
    [
      "CAMLreturn(ml_check_constructed(GtkBoxed_adopt_to_ml(obj), \
       \"gtk_boxed_new\"));";
    ];
  Helpers.check_contains
    (boxed ~throws:true "gtk_boxed_load")
    [
      "if (error == NULL) \
       CAMLreturn(Res_Ok(ml_check_constructed(GtkBoxed_adopt_to_ml(obj), \
       \"gtk_boxed_load\")));";
    ];
  Alcotest.(check bool)
    "the converter of a GObject raises by itself" false
    (Helpers.string_contains
       (constructor ~c_type:"GtkWidget" ~class_name:"Widget" "gtk_widget_new")
       "ml_check_constructed")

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

let test_ref_and_unref_are_not_generated () =
  let is_skipped entity_kind name =
    Gir_gen_lib.Generate.Filtering.should_skip_method_binding ~ctx ~entity_kind
      (make_gir_method ~method_name:name ~c_identifier:("gtk_boxed_" ^ name)
         ~return_type:void_type ())
  in
  List.iter
    (fun (name, expected) ->
      Alcotest.(check bool)
        ("record " ^ name) expected
        (is_skipped Gir_gen_lib.Generate.Filtering.Record name);
      Alcotest.(check bool)
        ("class " ^ name) expected
        (is_skipped Gir_gen_lib.Generate.Filtering.Class name))
    [ ("ref", true); ("unref", true); ("ref_formats", false) ]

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
    Alcotest.test_case "Bytes follow the transfer" `Quick
      test_bytes_follow_the_transfer;
    Alcotest.test_case "Errors follow the transfer" `Quick
      test_errors_follow_the_transfer;
    Alcotest.test_case "Inout record reads back the struct" `Quick
      test_inout_record_reads_back_the_struct;
    Alcotest.test_case "List elements follow the transfer" `Quick
      test_list_elements_follow_transfer;
    Alcotest.test_case "Borrowed GObject elements are referenced" `Quick
      test_borrowed_gobject_elements_are_referenced;
    Alcotest.test_case "Consumed object is referenced" `Quick
      test_consumed_object_is_referenced;
    Alcotest.test_case "Consumed instance is referenced" `Quick
      test_consumed_instance_is_referenced;
    Alcotest.test_case "Untyped object may be NULL" `Quick
      test_untyped_object_may_be_null;
    Alcotest.test_case "String that C made for the caller is freed" `Quick
      test_owned_string_is_freed;
    Alcotest.test_case "String that C takes over is copied" `Quick
      test_string_that_c_takes_over_is_copied;
    Alcotest.test_case "String element is not freed" `Quick
      test_string_element_is_not_freed;
    Alcotest.test_case "Constructor follows the transfer" `Quick
      test_constructor_follows_transfer;
    Alcotest.test_case "Record constructor checks for NULL" `Quick
      test_record_constructor_checks_for_null;
    Alcotest.test_case "Embedded array elements are always copied" `Quick
      test_embedded_array_elements_are_always_copied;
    Alcotest.test_case "Borrowed record that cannot be copied is not generated"
      `Quick test_borrowed_uncopyable_record_is_not_generated;
    Alcotest.test_case "Methods named ref and unref are not generated" `Quick
      test_ref_and_unref_are_not_generated;
    Alcotest.test_case "Record destroy method is not generated" `Quick
      test_destroy_is_a_record_destructor;
    Alcotest.test_case "Plain data holds no pointers" `Quick test_is_plain_data;
  ]
