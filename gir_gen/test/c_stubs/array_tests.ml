(* Array Handling Tests - validates array conversion code generation *)

open Gir_gen_lib.Types
open Type_factory

(* Aliases retained for tests that use generate_c_method directly:
   test_nonpointer_array_without_length_raises (check_raises),
   test_pointer_array_without_length_uses_null_termination (raw string check),
   test_generate_methods_skips_failing_method (passed as callback). *)
let create_test_context = Helpers.create_test_context
let parse_c_string = C_parser.parse_c_code
let find_function = C_ast.find_function
let generate_c_method = Gir_gen_lib.Generate.C_stub_method.generate_c_method
let utf8_element = make_gir_type ~name:"utf8" ~c_type:"char*" ()
let gint_element = make_gir_type ~name:"gint" ~c_type:"gint" ()

(* =================================================================== *)
(* Array Input Parameter Tests *)
(* =================================================================== *)

let test_zero_terminated_string_array_input () =
  let meth =
    make_gir_method ~method_name:"set_authors"
      ~c_identifier:"gtk_about_dialog_set_authors" ~return_type:void_type
      ~parameters:
        [
          make_gir_param ~param_name:"authors"
            ~param_type:
              (make_gir_type ~name:"utf8" ~c_type:"const char**"
                 ~array:
                   (make_gir_array ~zero_terminated:false
                      ~element_type:utf8_element ())
                 ())
            ~direction:In ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method
      ~log_label:"zero-terminated string array input" ~c_type:"GtkAboutDialog"
      ~class_name:"AboutDialog" meth
  in
  Alcotest.(check int) "Has 2 parameters" 2 (C_ast.get_param_count func);
  let var_decls = C_ast.get_var_decls func in
  Alcotest.(check bool)
    "Has variable declarations" true
    (List.length var_decls > 0);
  Alcotest.(check bool)
    "Has cleanup code" true
    (C_validation.calls_g_free func "c_arg1")

(* ===================================================================*)
(* Array Return Value Tests *)
(* =================================================================== *)

let test_zero_terminated_string_array_return () =
  let meth =
    make_gir_method ~method_name:"get_artists"
      ~c_identifier:"gtk_about_dialog_get_artists"
      ~return_type:
        (make_gir_type ~name:"utf8" ~c_type:"const char* const*"
           ~array:
             (make_gir_array ~zero_terminated:false ~element_type:utf8_element
                ())
           ())
      ~parameters:[] ()
  in
  let func =
    Helpers.generate_and_find_c_method
      ~log_label:"zero-terminated string array return" ~c_type:"GtkAboutDialog"
      ~class_name:"AboutDialog" meth
  in
  Alcotest.(check bool)
    "Computes length by counting to NULL" true
    (C_validation.counts_to_null func "result");
  Alcotest.(check bool)
    "Allocates OCaml array" true
    (C_validation.calls_caml_alloc func);
  Alcotest.(check bool)
    "Converts elements in loop" true
    (C_validation.has_conversion_loop func)

(* =================================================================== *)
(* Array with Length Parameter Tests *)
(* =================================================================== *)

let test_array_with_length_parameter () =
  let meth =
    make_gir_method ~method_name:"set_items" ~c_identifier:"gtk_list_set_items"
      ~return_type:void_type
      ~parameters:
        [
          make_gir_param ~param_name:"items"
            ~param_type:
              (make_gir_type ~name:"gint" ~c_type:"gint*"
                 ~array:
                   (make_gir_array ~length:1 ~zero_terminated:false
                      ~element_type:gint_element ())
                 ())
            ~direction:In ();
          make_gir_param ~param_name:"n_items" ~param_type:gint_type
            ~direction:In ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method ~log_label:"array with length parameter"
      ~c_type:"GtkList" ~class_name:"List" meth
  in
  Alcotest.(check int)
    "Takes self and the array, not the length" 2
    (C_ast.get_param_count func);
  let var_decls = C_ast.get_var_decls func in
  Alcotest.(check bool)
    "Has variable declarations" true
    (List.length var_decls > 0);
  Alcotest.(check bool)
    "Calls underlying C function" true
    (C_validation.calls_c_function func "gtk_list_set_items")

let gint_param param_name =
  make_gir_param ~param_name ~param_type:gint_type ~direction:In ()

let gint_array_param ?nullable ~length param_name =
  make_gir_param ~param_name
    ~param_type:
      (make_gir_type ~name:"gint" ~c_type:"gint*" ?nullable
         ~array:
           (make_gir_array ~length ~zero_terminated:false
              ~element_type:gint_element ())
         ())
    ~direction:In ()

let make_set_items parameters =
  make_gir_method ~method_name:"set_items" ~c_identifier:"gtk_list_set_items"
    ~return_type:void_type ~parameters ()

let generate_set_items parameters =
  Helpers.generate_and_find_c_method ~c_type:"GtkList" ~class_name:"List"
    (make_set_items parameters)

(* Whether each argument of the call is the variable that holds the length *)
let check_length_argument func ~c_function ~length_var expected =
  let args =
    C_validation.arguments_of_call func c_function
    |> Helpers.assert_some_value c_function
  in
  Alcotest.(check (list bool))
    (Printf.sprintf "%s is passed as the length and nothing else" length_var)
    expected
    (List.map
       (function C_ast.Var v -> String.equal v length_var | _ -> false)
       args)

let test_length_after_array_is_array_length () =
  let func =
    generate_set_items
      [
        gint_array_param ~length:1 "items";
        gint_param "n_items";
        gint_param "position";
      ]
  in
  check_length_argument func ~c_function:"gtk_list_set_items"
    ~length_var:"arg1_length"
    [ false; false; true; false ]

let test_length_before_array_is_array_length () =
  let func =
    generate_set_items
      [
        gint_param "per_line";
        gint_param "n_items";
        gint_array_param ~length:1 "items";
      ]
  in
  check_length_argument func ~c_function:"gtk_list_set_items"
    ~length_var:"arg2_length"
    [ false; false; true; false ]

let test_constructor_length_is_array_length () =
  let ctor =
    make_gir_constructor ~ctor_name:"new_from_items"
      ~c_identifier:"gtk_list_new_from_items"
      ~ctor_parameters:
        [ gint_array_param ~length:1 "items"; gint_param "n_items" ]
      ()
  in
  let c_code =
    Gir_gen_lib.Generate.C_stub_constructor.generate_c_constructor
      ~ctx:(create_test_context ()) ~c_type:"GtkList" ~class_name:"List" ctor
  in
  let func =
    find_function (parse_c_string c_code) "ml_gtk_list_new_from_items"
    |> Helpers.assert_some_value "ml_gtk_list_new_from_items"
  in
  check_length_argument func ~c_function:"gtk_list_new_from_items"
    ~length_var:"arg1_length" [ false; true ]

let parameter_names = List.map (fun (p : gir_param) -> p.param_name)

let test_lengths_are_not_ocaml_parameters () =
  let visible = Gir_gen_lib.Length_parameter.filtered_method_parameters in
  Alcotest.(check (list string))
    "in-array keeps the other parameters" [ "per_line"; "items" ]
    (make_set_items
       [
         gint_param "per_line";
         gint_param "n_items";
         gint_array_param ~length:1 "items";
       ]
    |> visible |> parameter_names);
  Alcotest.(check (list string))
    "an out-length of an in-array is a result" [ "items"; "n_used" ]
    (make_set_items
       [
         gint_array_param ~length:1 "items";
         make_gir_param ~param_name:"n_used" ~param_type:gint_type
           ~direction:Out ();
       ]
    |> visible |> parameter_names);
  Alcotest.(check (list string))
    "length of the returned array" [ "n_other" ]
    (make_gir_method ~method_name:"get_items" ~c_identifier:"gtk_list_get_items"
       ~return_type:
         (make_gir_type ~name:"gint" ~c_type:"gint*"
            ~array:
              (make_gir_array ~length:0 ~zero_terminated:false
                 ~element_type:gint_element ())
            ())
       ~parameters:
         [
           make_gir_param ~param_name:"n_items" ~param_type:gint_type
             ~direction:Out ();
           make_gir_param ~param_name:"n_other" ~param_type:gint_type
             ~direction:Out ();
         ]
       ()
    |> visible |> parameter_names)

let set_text ?nullable length_unit =
  make_set_items
    [
      make_gir_param ~param_name:"text" ~param_type:utf8_element ?nullable
        ~direction:In ();
      make_gir_param ~param_name:"len" ~param_type:gint_type ~direction:In
        ~length_of:{ string_index = 0; length_unit }
        ();
      gint_param "position";
    ]

let test_string_lengths () =
  let check_code name ?nullable length_unit expected =
    let meth = set_text ?nullable length_unit in
    Alcotest.(check (list string))
      "parameters" [ "text"; "position" ]
      (parameter_names
         (Gir_gen_lib.Length_parameter.filtered_method_parameters meth));
    let c_code =
      generate_c_method ~ctx:(create_test_context ()) ~c_type:"GtkList" meth
        "List"
    in
    Alcotest.(check bool)
      name true
      (Helpers.string_contains c_code (expected ^ ", Int_val(arg2)"))
  in
  check_code "bytes" Bytes "caml_string_length(arg1)";
  check_code "characters" Characters
    "g_utf8_strlen(String_val(arg1), caml_string_length(arg1))";
  check_code "nullable" ~nullable:true Bytes
    "(Is_some(arg1) ? caml_string_length(Some_val(arg1)) : 0)"

let test_elements_per_length () =
  let func =
    generate_set_items
      [
        make_gir_param ~param_name:"ranges"
          ~param_type:
            (make_gir_type ~name:"gint" ~c_type:"gint*"
               ~transfer_ownership:TransferFull
               ~array:
                 (make_gir_array ~length:1 ~elements_per_length:2
                    ~element_type:gint_element ())
               ())
          ~direction:Out ();
        make_gir_param ~param_name:"n_ranges" ~param_type:gint_type
          ~direction:Out ();
      ]
  in
  Alcotest.(check bool)
    "the length is not the parameter itself" false
    (List.exists
       (function
         | C_ast.VarDecl (_, "out1_length", Some (C_ast.Var "out2")) -> true
         | _ -> false)
       func.C_ast.body)

let test_arrays_sharing_a_length_are_checked () =
  let checks_length parameters =
    C_validation.calls_c_function
      (generate_set_items parameters)
      "ml_check_array_length"
  in
  let columns = gint_array_param ~length:2 "columns" in
  Alcotest.(check bool)
    "two arrays" true
    (checks_length
       [ columns; gint_array_param ~length:2 "values"; gint_param "n_values" ]);
  Alcotest.(check bool)
    "one array" false
    (checks_length [ columns; gint_param "position"; gint_param "n_columns" ])

let test_nullable_arrays_sharing_a_length_raise () =
  Alcotest.check_raises "Fails for nullable arrays that share a length"
    (Failure "gtk_list_set_items: nullable arrays share a length parameter")
    (fun () ->
      ignore
        (generate_set_items
           [
             gint_array_param ~length:2 "columns";
             gint_array_param ~nullable:true ~length:2 "values";
             gint_param "n_values";
           ]))

let gint_fixed_array_param ?nullable ~fixed_size param_name =
  make_gir_param ~param_name
    ~param_type:
      (make_gir_type ~name:"gint" ~c_type:"const gint*" ?nullable
         ~array:(make_gir_array ~fixed_size ~element_type:gint_element ())
         ())
    ~direction:In ()

let check_fixed_size_checked func ~arg_name ~size =
  match C_validation.arguments_of_call func "ml_check_array_length" with
  | Some (C_ast.Var array :: C_ast.IntLiteral expected :: _) ->
      Alcotest.(check (pair string int))
        "array and its size" (arg_name, size) (array, expected)
  | Some _ -> Alcotest.fail "unexpected arguments to ml_check_array_length"
  | None -> Alcotest.fail "ml_check_array_length is not called"

let test_method_fixed_size_array_is_checked () =
  let func =
    generate_set_items
      [ gint_param "position"; gint_fixed_array_param ~fixed_size:4 "widths" ]
  in
  check_fixed_size_checked func ~arg_name:"arg2" ~size:4

let test_constructor_fixed_size_array_is_checked () =
  let ctor =
    make_gir_constructor ~ctor_name:"new_from_widths"
      ~c_identifier:"gtk_list_new_from_widths"
      ~ctor_parameters:[ gint_fixed_array_param ~fixed_size:3 "widths" ]
      ()
  in
  let c_code =
    Gir_gen_lib.Generate.C_stub_constructor.generate_c_constructor
      ~ctx:(create_test_context ()) ~c_type:"GtkList" ~class_name:"List" ctor
  in
  let func =
    find_function (parse_c_string c_code) "ml_gtk_list_new_from_widths"
    |> Helpers.assert_some_value "ml_gtk_list_new_from_widths"
  in
  check_fixed_size_checked func ~arg_name:"arg1" ~size:3

let test_nullable_fixed_size_array_check () =
  let checks =
    Gir_gen_lib.Generate.C_stub_lengths.(
      of_parameters
        [ gint_fixed_array_param ~nullable:true ~fixed_size:4 "widths" ]
      |> checks ~c_identifier:"gtk_list_set_items")
  in
  Alcotest.(check (list string))
    "only an array that is there is checked"
    [
      "if (Is_some(arg1)) ml_check_array_length(Some_val(arg1), 4, \
       \"gtk_list_set_items.widths\");";
    ]
    checks

(* =================================================================== *)
(* Out-Parameter Array Tests *)
(* =================================================================== *)

let test_out_parameter_array_with_length () =
  let meth =
    make_gir_method ~method_name:"get_selection"
      ~c_identifier:"gtk_list_get_selection" ~return_type:void_type
      ~parameters:
        [
          make_gir_param ~param_name:"indices"
            ~param_type:
              (make_gir_type ~name:"gint" ~c_type:"gint*"
                 ~transfer_ownership:TransferFull
                 ~array:
                   (make_gir_array ~length:1 ~zero_terminated:false
                      ~element_type:gint_element ())
                 ())
            ~direction:Out ();
          make_gir_param ~param_name:"n_indices" ~param_type:gint_type
            ~direction:Out ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method
      ~log_label:"out-parameter array with length" ~c_type:"GtkList"
      ~class_name:"List" meth
  in
  Alcotest.(check int) "Has 1 parameter (self)" 1 (C_ast.get_param_count func);
  let var_decls = C_ast.get_var_decls func in
  Alcotest.(check bool)
    "Declares local variables" true
    (List.length var_decls > 0);
  Alcotest.(check bool)
    "Calls underlying C function" true
    (C_validation.calls_c_function func "gtk_list_get_selection")

let test_out_parameter_string_array () =
  let meth =
    make_gir_method ~method_name:"get_names"
      ~c_identifier:"gtk_widget_get_names" ~return_type:void_type
      ~parameters:
        [
          make_gir_param ~param_name:"names"
            ~param_type:
              (make_gir_type ~name:"utf8" ~c_type:"char**"
                 ~transfer_ownership:TransferFull
                 ~array:
                   (make_gir_array ~length:1 ~zero_terminated:false
                      ~element_type:utf8_element ())
                 ())
            ~direction:Out ();
          make_gir_param ~param_name:"n_names" ~param_type:gint_type
            ~direction:Out ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method ~log_label:"out-parameter string array"
      ~c_type:"GtkWidget" ~class_name:"Widget" meth
  in
  Alcotest.(check bool)
    "Allocates OCaml array" true
    (C_validation.calls_caml_alloc func);
  Alcotest.(check bool)
    "Has conversion loop" true
    (C_validation.has_conversion_loop func);
  let has_cleanup =
    List.exists
      (function
        | C_ast.ExprStmt (C_ast.Call ("g_free", _)) -> true | _ -> false)
      func.C_ast.body
  in
  Alcotest.(check bool)
    "Frees array after conversion (transfer-full)" true has_cleanup

(* =================================================================== *)
(* Memory Management Tests *)
(* =================================================================== *)

let test_array_cleanup_transfer_none () =
  let meth =
    make_gir_method ~method_name:"set_values"
      ~c_identifier:"gtk_widget_set_values" ~return_type:void_type
      ~parameters:
        [
          make_gir_param ~param_name:"values"
            ~param_type:
              (make_gir_type ~name:"utf8" ~c_type:"const char**"
                 ~array:
                   (make_gir_array ~zero_terminated:true
                      ~element_type:utf8_element ())
                 ())
            ~direction:In ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method ~log_label:"array cleanup transfer-none"
      ~c_type:"GtkWidget" ~class_name:"Widget" meth
  in
  Alcotest.(check bool)
    "Frees array after call" true
    (C_validation.calls_g_free func "c_arg1")

let test_array_cleanup_transfer_full () =
  let meth =
    make_gir_method ~method_name:"set_owned_values"
      ~c_identifier:"gtk_widget_set_owned_values" ~return_type:void_type
      ~parameters:
        [
          make_gir_param ~param_name:"values"
            ~param_type:
              (make_gir_type ~name:"utf8" ~c_type:"char**"
                 ~transfer_ownership:TransferFull
                 ~array:
                   (make_gir_array ~zero_terminated:true
                      ~element_type:utf8_element ())
                 ())
            ~direction:In ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method ~log_label:"array cleanup transfer-full"
      ~c_type:"GtkWidget" ~class_name:"Widget" meth
  in
  Alcotest.(check bool)
    "Does not free array (transfer-full)" false
    (C_validation.calls_g_free func "c_arg1")

(* =================================================================== *)
(* GPtrArray Handling Tests *)
(* =================================================================== *)

let test_gptr_array_return () =
  let meth =
    make_gir_method ~method_name:"get_element_stack"
      ~c_identifier:"gtk_buildable_parse_context_get_element_stack"
      ~return_type:
        (make_gir_type ~name:"utf8" ~c_type:"GPtrArray*"
           ~array:
             (make_gir_array ~zero_terminated:false ~element_type:utf8_element
                ())
           ())
      ~parameters:
        [
          make_gir_param ~param_name:"context"
            ~param_type:
              (make_gir_type ~name:"BuildableParseContext"
                 ~c_type:"GtkBuildableParseContext*" ())
            ~direction:In ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method ~log_label:"GPtrArray return"
      ~c_type:"GtkBuildableParseContext" ~class_name:"BuildableParseContext"
      meth
  in
  Alcotest.(check bool)
    "Has variable declarations for GPtrArray handling" true
    (List.length (C_ast.get_var_decls func) > 0);
  Alcotest.(check bool)
    "Allocates OCaml array" true
    (C_validation.calls_caml_alloc func);
  Alcotest.(check bool)
    "Converts elements in loop" true
    (C_validation.has_conversion_loop func)

let test_gptr_array_transfer_full () =
  let ginet_address_element =
    make_gir_type ~name:"GInetAddress" ~c_type:"GInetAddress*" ()
  in
  let meth =
    make_gir_method ~method_name:"get_ip_addresses"
      ~c_identifier:"g_tls_certificate_get_ip_addresses"
      ~return_type:
        (make_gir_type ~name:"GInetAddress" ~c_type:"GPtrArray*"
           ~transfer_ownership:TransferFull
           ~array:
             (make_gir_array ~zero_terminated:false
                ~element_type:ginet_address_element ())
           ())
      ~parameters:
        [
          make_gir_param ~param_name:"cert"
            ~param_type:
              (make_gir_type ~name:"GTlsCertificate" ~c_type:"GTlsCertificate*"
                 ())
            ~direction:In ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method
      ~log_label:"GPtrArray return with transfer-full" ~c_type:"GTlsCertificate"
      ~class_name:"TlsCertificate" meth
  in
  Alcotest.(check bool)
    "Has variable declarations for GPtrArray handling" true
    (List.length (C_ast.get_var_decls func) > 0);
  Alcotest.(check bool)
    "Allocates OCaml array" true
    (C_validation.calls_caml_alloc func);
  Alcotest.(check bool)
    "Converts elements in loop" true
    (C_validation.has_conversion_loop func)

let test_gptr_array_with_incompatible_element_type () =
  let gdk_time_coord_element =
    make_gir_type ~name:"GdkTimeCoord" ~c_type:"GdkTimeCoord*" ()
  in
  let meth =
    make_gir_method ~method_name:"get_time_coords"
      ~c_identifier:"gdk_event_get_history"
      ~return_type:
        (make_gir_type ~name:"GdkTimeCoord" ~c_type:"GPtrArray*"
           ~array:
             (make_gir_array ~zero_terminated:false
                ~element_type:gdk_time_coord_element ())
           ())
      ~parameters:
        [
          make_gir_param ~param_name:"event"
            ~param_type:(make_gir_type ~name:"GdkEvent" ~c_type:"GdkEvent*" ())
            ~direction:In ();
        ]
      ()
  in
  let func =
    Helpers.generate_and_find_c_method
      ~log_label:"GPtrArray with struct elements" ~c_type:"GdkEvent"
      ~class_name:"Event" meth
  in
  Alcotest.(check bool)
    "Has variable declarations for GPtrArray handling" true
    (List.length (C_ast.get_var_decls func) > 0);
  Alcotest.(check bool)
    "Allocates OCaml array" true
    (C_validation.calls_caml_alloc func);
  Alcotest.(check bool)
    "Converts elements in loop" true
    (C_validation.has_conversion_loop func)

(* =================================================================== *)
(* Non-Pointer Array Without Length Tests (c_stub_array_conv.ml fix) *)
(* =================================================================== *)

let test_nonpointer_array_without_length_raises () =
  let ctx = create_test_context () in
  let meth =
    make_gir_method ~method_name:"get_values"
      ~c_identifier:"gtk_widget_get_values"
      ~return_type:
        (make_gir_type ~name:"gint" ~c_type:"gint*"
           ~array:
             (make_gir_array ~zero_terminated:false ~element_type:gint_element
                ())
           ())
      ~parameters:[] ()
  in
  Alcotest.check_raises "Fails for non-pointer array without length"
    (Failure
       "Array has no length information for result (element type: gint). \
        Either zero-terminated, length, or fixed-size attribute required.")
    (fun () ->
      ignore (generate_c_method ~ctx ~c_type:"GtkWidget" meth "Widget"))

let test_pointer_array_without_length_uses_null_termination () =
  let ctx = create_test_context () in
  let meth =
    make_gir_method ~method_name:"get_tags" ~c_identifier:"gtk_widget_get_tags"
      ~return_type:
        (make_gir_type ~name:"utf8" ~c_type:"const char**"
           ~array:
             (make_gir_array ~zero_terminated:false ~element_type:utf8_element
                ())
           ())
      ~parameters:[] ()
  in
  let c_code = generate_c_method ~ctx ~c_type:"GtkWidget" meth "Widget" in
  Helpers.log_generated_c_code "pointer array without length" c_code;
  (* The C_parser does not model while/for loop bodies or their conditions, so
     there is no AST-based way to assert that a "!= NULL" termination check is
     present. String search is the only available mechanism for this particular
     structural pattern. This is an acknowledged exception for this one check. *)
  Alcotest.(check bool)
    "Counts up to NULL, unless there is no array" true
    (Helpers.string_contains c_code
       "while (result != NULL && result[result_length] != NULL)")

(* =================================================================== *)
(* generate_methods Skips Failing Method Tests (c_stub_helpers.ml fix) *)
(* =================================================================== *)

let test_generate_methods_skips_failing_method () =
  let ctx = create_test_context () in
  let buf = Buffer.create 4096 in
  let valid_method =
    make_gir_method ~method_name:"do_something"
      ~c_identifier:"gtk_widget_do_something" ~return_type:void_type
      ~parameters:[] ()
  in
  (* Failing method - returns gint array without length info (will raise Failure) *)
  let failing_method =
    make_gir_method ~method_name:"get_values"
      ~c_identifier:"gtk_widget_get_values"
      ~return_type:
        (make_gir_type ~name:"gint" ~c_type:"gint*"
           ~array:
             (make_gir_array ~zero_terminated:false ~element_type:gint_element
                ())
           ())
      ~parameters:[] ()
  in
  Gir_gen_lib.Generate.C_stub_helpers.generate_methods ~ctx ~c_type:"GtkWidget"
    ~class_name:"Widget" ~buf ~generator:generate_c_method
    ~entity_kind:Gir_gen_lib.Generate.Filtering.Class
    [ valid_method; failing_method ];
  let output = Buffer.contents buf in
  let output_functions = C_parser.parse_c_code output in
  Helpers.assert_some "Valid method is in output"
    (C_ast.find_function output_functions "ml_gtk_widget_do_something");
  Alcotest.(check bool)
    "Failing method is NOT in output" true
    (Option.is_none
       (C_ast.find_function output_functions "ml_gtk_widget_get_values"))

(* =================================================================== *)
(* Test Suite *)
(* =================================================================== *)

(* =================================================================== *)
(* Nullable Array Return Value Tests *)
(* =================================================================== *)

(* Simulates gtk_tree_path_get_indices_with_depth:
   - Returns int ptr that can be NULL (nullable="1" in GIR)
   - Has a length out-parameter (the depth int ptr)
   - OCaml signature: int array option paired with int
   The generator must emit Val_none/Val_some wrapping. *)
let test_nullable_length_linked_array_return_emits_val_none () =
  let meth =
    make_gir_method ~method_name:"get_indices_with_depth"
      ~c_identifier:"gtk_tree_path_get_indices_with_depth"
      ~return_type:
        (make_gir_type ~name:"gint" ~c_type:"int*" ~nullable:true
           ~array:
             (make_gir_array ~length:0 ~zero_terminated:false
                ~element_type:gint_element ())
           ())
      ~parameters:
        [
          make_gir_param ~param_name:"depth" ~param_type:gint_type
            ~direction:Out ();
        ]
      ()
  in
  let ctx = create_test_context () in
  let c_code = generate_c_method ~ctx ~c_type:"GtkTreePath" meth "TreePath" in
  Helpers.log_generated_c_code
    "nullable length-linked array return emits Val_none" c_code;
  (* Val_none and Val_some appear as identifiers inside a multi-line if/else
     block that the C_parser line-by-line model does not parse as IfStmt.
     String search is the only available mechanism for this structural pattern.
     This is an acknowledged exception, analogous to the != NULL check in
     test_pointer_array_without_length_uses_null_termination. *)
  Alcotest.(check bool)
    "Emits Val_none for NULL case" true
    (Helpers.string_contains c_code "Val_none");
  Alcotest.(check bool)
    "Emits Val_some for non-NULL case" true
    (Helpers.string_contains c_code "Val_some")

(* Non-nullable length-linked array return: no option wrapping should appear. *)
let test_non_nullable_length_linked_array_return_no_val_none () =
  let meth =
    make_gir_method ~method_name:"get_values"
      ~c_identifier:"gtk_widget_get_values"
      ~return_type:
        (make_gir_type ~name:"gint" ~c_type:"int*" ~nullable:false
           ~array:
             (make_gir_array ~length:0 ~zero_terminated:false
                ~element_type:gint_element ())
           ())
      ~parameters:
        [
          make_gir_param ~param_name:"n_values" ~param_type:gint_type
            ~direction:Out ();
        ]
      ()
  in
  let ctx = create_test_context () in
  let c_code = generate_c_method ~ctx ~c_type:"GtkWidget" meth "Widget" in
  (* See comment in test_nullable_length_linked_array_return_emits_val_none for
     why string search is used here. *)
  Alcotest.(check bool)
    "Non-nullable array return does NOT emit Val_none" false
    (Helpers.string_contains c_code "Val_none");
  Alcotest.(check bool)
    "Non-nullable array return does NOT emit Val_some" false
    (Helpers.string_contains c_code "Val_some");
  Alcotest.(check bool)
    "Non-nullable array return still allocates OCaml array" true
    (Helpers.string_contains c_code "caml_alloc");
  Alcotest.(check bool)
    "An array that C doesn't return has no elements" true
    (Helpers.string_contains c_code "int result_length = result == NULL ? 0 : ")

let tests =
  [
    Alcotest.test_case "Zero-terminated string array input" `Quick
      test_zero_terminated_string_array_input;
    Alcotest.test_case "Zero-terminated string array return" `Quick
      test_zero_terminated_string_array_return;
    Alcotest.test_case "Array with explicit length parameter" `Quick
      test_array_with_length_parameter;
    Alcotest.test_case "Length after its array is the array's length" `Quick
      test_length_after_array_is_array_length;
    Alcotest.test_case "Length before its array is the array's length" `Quick
      test_length_before_array_is_array_length;
    Alcotest.test_case "Constructor length is the array's length" `Quick
      test_constructor_length_is_array_length;
    Alcotest.test_case "Array lengths are not OCaml parameters" `Quick
      test_lengths_are_not_ocaml_parameters;
    Alcotest.test_case "String lengths come from the string" `Quick
      test_string_lengths;
    Alcotest.test_case "Elements per length multiplies the length" `Quick
      test_elements_per_length;
    Alcotest.test_case "Arrays that share a length are checked" `Quick
      test_arrays_sharing_a_length_are_checked;
    Alcotest.test_case "Nullable arrays that share a length raise" `Quick
      test_nullable_arrays_sharing_a_length_raise;
    Alcotest.test_case "Fixed-size array of a method is checked" `Quick
      test_method_fixed_size_array_is_checked;
    Alcotest.test_case "Fixed-size array of a constructor is checked" `Quick
      test_constructor_fixed_size_array_is_checked;
    Alcotest.test_case "Nullable fixed-size array is checked if present" `Quick
      test_nullable_fixed_size_array_check;
    Alcotest.test_case "Out-parameter array with length" `Quick
      test_out_parameter_array_with_length;
    Alcotest.test_case "Out-parameter string array" `Quick
      test_out_parameter_string_array;
    Alcotest.test_case "Array cleanup with transfer-none" `Quick
      test_array_cleanup_transfer_none;
    Alcotest.test_case "Array cleanup with transfer-full" `Quick
      test_array_cleanup_transfer_full;
    Alcotest.test_case "GPtrArray return (transfer-none)" `Quick
      test_gptr_array_return;
    Alcotest.test_case "GPtrArray return (transfer-full)" `Quick
      test_gptr_array_transfer_full;
    Alcotest.test_case "GPtrArray with struct elements" `Quick
      test_gptr_array_with_incompatible_element_type;
    Alcotest.test_case "Non-pointer array without length raises" `Quick
      test_nonpointer_array_without_length_raises;
    Alcotest.test_case "Pointer array without length uses NULL-termination"
      `Quick test_pointer_array_without_length_uses_null_termination;
    Alcotest.test_case "generate_methods skips failing method" `Quick
      test_generate_methods_skips_failing_method;
    Alcotest.test_case
      "Nullable length-linked array return emits Val_none/Val_some" `Quick
      test_nullable_length_linked_array_return_emits_val_none;
    Alcotest.test_case
      "Non-nullable length-linked array return has no Val_none/Val_some" `Quick
      test_non_nullable_length_linked_array_return_no_val_none;
  ]
