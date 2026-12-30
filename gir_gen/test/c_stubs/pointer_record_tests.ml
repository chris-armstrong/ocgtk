(* Value records whose struct points to other memory: which structs qualify,
   how each kind of pointer is converted, and that a stub frees what it
   allocated for a call. *)

open Gir_gen_lib.Types
open Type_factory
module Ownership = Gir_gen_lib.Record_ownership
module Value_record = Gir_gen_lib.Generate.Value_record

let bool_ = Alcotest.bool
let string_ = Alcotest.string
let check = Alcotest.check

let field ?field_non_null ?field_default name field_type =
  make_gir_record_field ~field_name:name ~field_type ?field_non_null
    ?field_default ()

let string_type = make_gir_type ~name:"utf8" ~c_type:"char*" ()
let guint8_type = make_gir_type ~name:"guint8" ~c_type:"guint8" ()

let pointer_to ?transfer_ownership ?nullable name =
  make_gir_type ~name
    ~c_type:("Gtk" ^ name ^ "*")
    ?transfer_ownership ?nullable ()

let strv_type =
  make_gir_type ~name:"array" ~c_type:"char**"
    ~array:(make_gir_array ~element_type:string_type ())
    ()

let widget = make_gir_class ~class_name:"Widget" ~c_type:"GtkWidget" ()

let point =
  make_gir_record ~record_name:"Point" ~c_type:"GtkPoint"
    ~glib_get_type:"gtk_point_get_type"
    ~fields:[ field "x" gint_type ]
    ()

let path =
  make_gir_record ~record_name:"Path" ~c_type:"GtkPath" ~opaque:true
    ~glib_get_type:"gtk_path_get_type" ()

(* One field of each kind *)
let entry_fields =
  [
    field "name" ~field_non_null:true string_type;
    field "hint" string_type;
    field "tags" strv_type;
    field "owner" (pointer_to "Widget");
    field "path" ~field_non_null:true (pointer_to "Path");
    field "level" ~field_default:"3" guint8_type;
    field "count" gint_type;
  ]

let entry =
  make_gir_record ~record_name:"Entry" ~c_type:"GtkEntry" ~fields:entry_fields
    ()

let ctx =
  {
    (Helpers.create_test_context ()) with
    records = [ point; path; entry ];
    classes = [ widget ];
  }

(* ---------- which records ------------------------------------------ *)

let test_which_records () =
  let is_value ?glib_get_type fields =
    Ownership.is_value_record ~ctx (make_gir_record ?glib_get_type ~fields ())
  in
  check bool_ "each kind of pointer" true (is_value entry_fields);
  check bool_ "a registered type has its own copy function" false
    (is_value ~glib_get_type:"gtk_entry_get_type" entry_fields);
  List.iter
    (fun (reason, gir_type) ->
      check bool_ reason false (is_value [ field "f" gir_type ]))
    [
      ("gpointer", make_gir_type ~name:"gpointer" ~c_type:"gpointer" ());
      ("pointer to a value record", pointer_to "Point");
      ( "pointer to a pointer",
        make_gir_type ~name:"Widget" ~c_type:"GtkWidget**" () );
      ( "array with a length field",
        make_gir_type ~name:"array" ~c_type:"char**"
          ~array:(make_gir_array ~length:1 ~element_type:string_type ())
          () );
    ];
  check bool_ "a callback, which has no type" false
    (is_value [ make_gir_record_field ~field_name:"activate" () ]);
  let is_plain = Ownership.is_plain_data ~ctx entry in
  check bool_ "not copied byte for byte" false is_plain

let test_non_null_must_have_an_effect () =
  match
    Value_record.fields ~ctx
      (make_gir_record ~fields:[ field ~field_non_null:true "f" strv_type ] ())
  with
  | exception Failure _ -> ()
  | (_ : Value_record.field list) ->
      Alcotest.fail "non_null was accepted on an array"

(* ---------- C converters ------------------------------------------- *)

let converters =
  let buf = Buffer.create 1024 in
  Gir_gen_lib.Generate.C_stub_record.generate_record_converters ~ctx ~buf entry;
  Buffer.contents buf

let find_function code name =
  C_ast.find_function (C_parser.parse_c_code code) name
  |> Helpers.assert_some_value name

let check_calls func expectations =
  List.iter
    (fun (callee, expected) ->
      check bool_
        (func.C_ast.name ^ " calls " ^ callee)
        expected
        (C_ast.function_calls_function func callee))
    expectations

let test_converters () =
  Helpers.log_generated_c_code "Entry" converters;
  check_calls
    (find_function converters "GtkEntry_copy_to_ml")
    [
      ("ml_check_non_null", true);
      ("caml_copy_string", true);
      ("ml_array_of_strv", true);
      ("g_object_ref", true);
      ("GtkPath_copy_to_ml", true);
    ];
  check_calls
    (find_function converters "GtkEntry_from_ml")
    [ ("g_strdup", true); ("ml_strv_of_array", true); ("GtkPath_val", true) ];
  check_calls
    (find_function converters "GtkEntry_clear")
    [ ("g_free", true); ("g_strfreev", true); ("g_object_unref", false) ]

(* Neither exists, so a stub that needs one does not compile. *)
let test_no_converter_that_changes_the_owner () =
  let functions = C_parser.parse_c_code converters in
  List.iter
    (fun name ->
      check bool_ name true
        (Option.is_none (C_ast.find_function functions name)))
    [ "GtkEntry_adopt_to_ml"; "GtkEntry_copy_from_ml" ]

(* Offset of [needle] in the converters *)
let position needle =
  Re.exec_opt (Re.compile (Re.str needle)) converters
  |> Option.map (fun group -> Re.Group.start group 0)
  |> Helpers.assert_some_value needle

let test_checked_fields_are_read_before_strings_are_copied () =
  check bool_ "count, then name" true
    (position "out->count =" < position "out->name =")

(* ---------- methods ------------------------------------------------ *)

let stub ?(return_type = void_type) param_types =
  let meth =
    make_gir_method ~method_name:"use" ~c_identifier:"gtk_widget_use"
      ~return_type
      ~parameters:
        (List.mapi
           (fun i param_type ->
             make_gir_param ~param_name:(Fmt.str "p%d" i) ~param_type ())
           param_types)
      ()
  in
  let code =
    Gir_gen_lib.Generate.C_stub_method.generate_c_method ~ctx
      ~c_type:"GtkWidget" meth "Widget"
  in
  Helpers.log_generated_c_code "use" code;
  code

let entries_type =
  make_gir_type ~name:"array" ~c_type:"const GtkEntry*"
    ~array:
      (make_gir_array ~length:1
         ~element_type:(make_gir_type ~name:"Entry" ~c_type:"GtkEntry" ())
         ())
    ()

let test_argument_is_cleared_after_the_call () =
  check_calls
    (find_function (stub [ pointer_to "Entry" ]) "ml_gtk_widget_use")
    [
      ("GtkEntry_from_ml", true);
      ("GtkEntry_clear", true);
      ("GtkEntry_val", false);
    ]

(* The C parser reads neither conditional expressions nor loops. *)
let check_contains code lines =
  List.iter
    (fun line -> check bool_ line true (Helpers.string_contains code line))
    lines

let test_nullable_argument () =
  check_contains
    (stub [ pointer_to ~nullable:true "Entry" ])
    [
      "Is_some(arg1) ? GtkEntry_from_ml(Some_val(arg1), &c_arg1) : NULL";
      "GtkEntry_clear(&c_arg1);";
    ]

let test_array_argument () =
  check_contains
    (stub [ entries_type; gint_type ])
    [
      "GtkEntry_from_ml(Field(arg1, i), &c_arg1[i]);";
      "for (int i = 0; i < arg1_length; i++) GtkEntry_clear(&c_arg1[i]);";
      "g_free(c_arg1);";
    ]

let test_argument_that_is_taken_over_is_refused () =
  match stub [ pointer_to ~transfer_ownership:TransferFull "Entry" ] with
  | exception Failure _ -> ()
  | (_ : string) -> Alcotest.fail "a transfer full argument was accepted"

let test_borrowed_result_is_generated () =
  let is_skipped name =
    Gir_gen_lib.Generate.Filtering.should_skip_method_binding ~ctx
      ~entity_kind:Class
      (make_gir_method ~method_name:"get" ~c_identifier:"gtk_widget_get"
         ~return_type:(pointer_to name) ())
  in
  check bool_ "skipped" false (is_skipped "Entry");
  check_calls
    (find_function
       (stub ~return_type:(pointer_to "Entry") [])
       "ml_gtk_widget_use")
    [ ("GtkEntry_copy_to_ml", true) ]

(* ---------- OCaml module ------------------------------------------- *)

let test_layer1_module () =
  let signature =
    Gir_gen_lib.Generate.Ml_interface.generate_ml_interface ~ctx
      ~output_mode:Interface ~class_name:"Entry" ~class_doc:None
      ~c_type:"GtkEntry" ~parent_chain:[] ~constructors:None ~methods:[]
      ~properties:[] ~entity_kind:Gir_gen_lib.Generate.Filtering.Record ()
    |> Ml_ast_helpers.parse_interface
  in
  let print_type = Fmt.str "%a" Ppxlib.Pprintast.core_type in
  let fields =
    match
      (Ml_ast_helpers.find_type_declaration_sig signature "t"
      |> Helpers.assert_some_value "t")
        .ptype_kind
    with
    | Ptype_record labels ->
        List.map
          (fun (label : Ppxlib.label_declaration) ->
            (label.pld_name.txt, print_type label.pld_type))
          labels
    | Ptype_abstract | Ptype_variant _ | Ptype_open ->
        Alcotest.fail "t is not a record"
  in
  check
    Alcotest.(list (pair string string))
    "fields"
    [
      ("name", "string");
      ("hint", "string option");
      ("tags", "string array");
      ("owner", "Widget.t option");
      ("path", "Path.t");
      ("level", "UInt8.t");
      ("count", "int");
    ]
    fields;
  let rec arguments (core_type : Ppxlib.core_type) =
    match core_type.ptyp_desc with
    | Ptyp_arrow (label, argument, result) ->
        let label =
          match label with
          | Nolabel -> ""
          | Labelled name -> name ^ ":"
          | Optional name -> "?" ^ name ^ ":"
        in
        (label ^ print_type argument) :: arguments result
    | _ -> [ print_type core_type ]
  in
  check
    Alcotest.(list string_)
    "make"
    [
      "name:string";
      "?hint:string";
      "?tags:string array";
      "?owner:Widget.t";
      "path:Path.t";
      "?level:UInt8.t";
      "count:int";
      "unit";
      "t";
    ]
    ((Ml_ast_helpers.find_value_declaration_sig signature "make"
     |> Helpers.assert_some_value "make")
       .pval_type |> arguments)

let tests =
  let case name f = Alcotest.test_case name `Quick f in
  [
    case "Which structs become records" test_which_records;
    case "non_null must have an effect" test_non_null_must_have_an_effect;
    case "Each kind of pointer is converted" test_converters;
    case "No converter changes the owner"
      test_no_converter_that_changes_the_owner;
    case "Checked fields are read before strings are copied"
      test_checked_fields_are_read_before_strings_are_copied;
    case "Argument is cleared after the call"
      test_argument_is_cleared_after_the_call;
    case "Nullable argument" test_nullable_argument;
    case "Array argument" test_array_argument;
    case "Argument that is taken over is refused"
      test_argument_that_is_taken_over_is_refused;
    case "Borrowed result is generated" test_borrowed_result_is_generated;
    case "Layer 1 module" test_layer1_module;
  ]
