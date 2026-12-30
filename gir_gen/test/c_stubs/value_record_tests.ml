(* Value records: plain data structs that become immutable OCaml records.
   Covers which records qualify, their C converters, what their methods return,
   and the OCaml type each layer declares. *)

open Gir_gen_lib.Types
open Type_factory
module Ownership = Gir_gen_lib.Record_ownership
module Value_record = Gir_gen_lib.Generate.Value_record
module Method_instance = Gir_gen_lib.Method_instance

let bool_ = Alcotest.bool
let string_ = Alcotest.string
let check = Alcotest.check
let float_type = make_gir_type ~name:"gfloat" ~c_type:"float" ()
let guint8_type = make_gir_type ~name:"guint" ~c_type:"guint" ()

let field ?(field_type = gint_type) ?is_private ?field_bits ?field_default
    ?field_version name =
  make_gir_record_field ~field_name:name ~field_type ?is_private ?field_bits
    ?field_default ?field_version ()

let float_field = field ~field_type:float_type
let embedded name = make_gir_type ~name ~c_type:("Gtk" ^ name) ()

let point =
  make_gir_record ~record_name:"Point" ~c_type:"GtkPoint"
    ~glib_get_type:"gtk_point_get_type"
    ~fields:[ float_field "x"; float_field "y" ]
    ()

let axes_type =
  make_gir_type ~name:"array"
    ~array:(make_gir_array ~fixed_size:3 ~element_type:float_type ())
    ()

(* One field of each shape *)
let mixed =
  make_gir_record ~record_name:"Mixed" ~c_type:"GtkMixed"
    ~fields:
      [
        field "count";
        field ~field_type:(embedded "Point") "origin";
        field ~field_type:axes_type "axes";
        field ~field_type:guint8_type ~field_bits:1 "is_set";
        field ~field_type:guint8_type ~field_bits:4 "level";
        field ~field_type:guint8_type ~field_bits:1 ~field_version:"4.10"
          ~field_default:"true" "is_new";
      ]
    ()

let hidden =
  make_gir_record ~record_name:"Hidden" ~c_type:"GtkHidden"
    ~fields:[ field ~is_private:true "x" ]
    ()

let ctx =
  { (Helpers.create_test_context ()) with records = [ point; mixed; hidden ] }

(* ---------- which records ------------------------------------------ *)

let test_which_records () =
  let is_value = Ownership.is_value_record ~ctx in
  check bool_ "public plain data" true (is_value mixed);
  check bool_ "a private field" false (is_value hidden);
  check bool_ "which stays plain data" true
    (Ownership.is_plain_data ~ctx hidden)

(* ---------- C converters ------------------------------------------- *)

let converters (record : gir_record) =
  let buf = Buffer.create 1024 in
  Gir_gen_lib.Generate.C_stub_record.generate_record_converters ~ctx ~buf record;
  let code = Buffer.contents buf in
  Helpers.log_generated_c_code record.record_name code;
  code

let converter (record : gir_record) suffix =
  let name = record.c_type ^ suffix in
  C_ast.find_function (C_parser.parse_c_code (converters record)) name
  |> Helpers.assert_some_value name

let check_calls func expectations =
  List.iter
    (fun (callee, expected) ->
      check bool_
        (func.C_ast.name ^ " calls " ^ callee)
        expected
        (C_ast.function_calls_function func callee))
    expectations

let test_flat_record_converters () =
  check_calls
    (converter point "_copy_to_ml")
    [
      ("Store_double_flat_field", true);
      ("Store_field", false);
      ("ml_gir_record_val_ptr_with_type", false);
    ];
  check bool_ "allocated as a float block" true
    (Helpers.string_contains (converters point)
       "caml_alloc(2 * Double_wosize, Double_array_tag)");
  check_calls
    (converter point "_adopt_to_ml")
    [ ("GtkPoint_copy_to_ml", true); ("g_boxed_free", true) ];
  check_calls (converter point "_copy_from_ml") [ ("g_boxed_copy", true) ]

let test_mixed_record_converters () =
  check_calls
    (converter mixed "_copy_to_ml")
    [
      ("Store_field", true);
      ("Val_int", true);
      ("Val_bool", true);
      ("GtkPoint_copy_to_ml", true);
      ("caml_alloc_float_array", true);
    ];
  check_calls
    (converter mixed "_from_ml")
    [
      ("ml_int_in_range", true);
      ("Bool_val", true);
      ("ml_check_array_length", true);
    ];
  check_calls (converter mixed "_adopt_to_ml") [ ("g_free", true) ];
  check_calls (converter mixed "_copy_from_ml") [ ("ml_gir_record_dup", true) ]

(* The C parser does not read a call's literal arguments back as text, nor
   preprocessor lines, so these check lines of the source. *)
let has_line code line =
  String.split_on_char '\n' code
  |> List.exists (fun l -> String.equal (String.trim l) line)

let test_integer_ranges () =
  let code = converters mixed in
  List.iter
    (fun line -> check bool_ line true (has_line code line))
    [
      {|out->count = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Gtk.Mixed.count");|};
      {|out->level = ml_int_in_range(Field(val, 4), 0, 15, "Gtk.Mixed.level");|};
    ]

let test_missing_field_reads_as_its_default () =
  let code = converters mixed in
  List.iter
    (fun line -> check bool_ line true (has_line code line))
    [
      "#if GTK_CHECK_VERSION(4,10,0)";
      "Store_field(result, 5, Val_bool(ptr->is_new));";
      "Store_field(result, 5, Val_true);";
    ]

let test_default_must_fit_the_field () =
  let default ~field_type text =
    Value_record.fields ~ctx
      (make_gir_record ~fields:[ field ~field_type ~field_default:text "f" ] ())
    |> Helpers.assert_head "field"
    |> Value_record.default
    |> Option.map (fun (default : Value_record.default) -> default.ml)
  in
  let check_default = check (Alcotest.option string_) in
  check_default "int" (Some "(-3)") (default ~field_type:gint_type "-3");
  match default ~field_type:gint_type "true" with
  | exception Failure _ -> ()
  | Some _ | None -> Alcotest.fail "an int field took the default true"

let test_gvalue_stubs () =
  let stubs (record : gir_record) =
    let buf = Buffer.create 256 in
    Gir_gen_lib.Generate.C_stub_value_record.emit_gvalue_stubs ~ctx ~buf record;
    C_parser.parse_c_code (Buffer.contents buf)
  in
  let stub name =
    C_ast.find_function (stubs point) name |> Helpers.assert_some_value name
  in
  check_calls
    (stub "ml_gtk_point_of_value")
    [ ("ml_gvalue_boxed_ptr", true); ("GtkPoint_copy_to_ml", true) ];
  check_calls
    (stub "ml_gtk_point_to_value")
    [ ("ml_gvalue_of_boxed_ptr", true); ("GtkPoint_val", true) ];
  check_calls
    (stub "ml_gtk_point_set_closure_arg")
    [ ("ml_closure_boxed_arg", true) ];
  check Alcotest.int "none without a GType" 0 (List.length (stubs mixed))

(* ---------- methods ------------------------------------------------ *)

let pointer_to ?transfer_ownership (record : gir_record) =
  make_gir_type ~name:record.record_name ~c_type:(record.c_type ^ "*")
    ?transfer_ownership ()

let meth ?(return_type = void_type) ?instance_is_const ?parameters name =
  make_gir_method ~method_name:name ~c_identifier:("gtk_point_" ^ name)
    ~return_type ?instance_is_const ?parameters ()

let float_param =
  make_gir_param ~param_name:"factor" ~param_type:gdouble_type ()

let returns_point = pointer_to point
let scale = meth ~parameters:[ float_param ] "scale"
let init = meth ~return_type:returns_point ~parameters:[ float_param ] "init"

let parse =
  meth ~return_type:gboolean_type
    ~parameters:
      [
        make_gir_param ~param_name:"spec"
          ~param_type:(make_gir_type ~name:"utf8" ~c_type:"const char*" ())
          ();
      ]
    "parse"

let get_length =
  meth ~return_type:gdouble_type ~instance_is_const:true "get_length"

let role_name = function
  | Instance_in -> "in"
  | Instance_updated -> "updated"
  | Instance_filled -> "filled"

let with_roles (record : gir_record) methods =
  Method_instance.set_roles ~ctx
    {
      record with
      methods;
      constructors =
        [
          make_gir_constructor ~ctor_name:"alloc"
            ~c_identifier:"gtk_point_alloc" ();
        ];
    }

let roles record methods =
  (with_roles record methods).methods
  |> List.map (fun (m : gir_method) ->
      (m.method_name, role_name m.instance_role))

let check_roles = check Alcotest.(list (pair string string))

let test_method_roles () =
  check_roles "value record"
    [
      ("scale", "updated");
      ("init", "filled");
      ("parse", "filled");
      ("get_length", "in");
    ]
    (roles point [ scale; init; parse; get_length ]);
  let init_hidden = meth ~return_type:(pointer_to hidden) "init" in
  check_roles "a record that hides its fields is still changed in place"
    [ ("scale", "in"); ("init", "filled") ]
    (roles hidden [ scale; init_hidden ])

let test_alloc_is_hidden_by_initialisers () =
  let constructors methods =
    List.length (with_roles point methods).constructors
  in
  check Alcotest.int "with init" 0 (constructors [ init ]);
  check Alcotest.int "without" 1 (constructors [ scale ])

let refined methods = with_roles point methods

let stub name =
  let record = refined [ scale; init; parse; get_length ] in
  let meth =
    List.find_opt
      (fun (m : gir_method) -> String.equal m.method_name name)
      record.methods
    |> Helpers.assert_some_value name
  in
  let code =
    Gir_gen_lib.Generate.C_stub_method.generate_c_method ~ctx ~c_type:"GtkPoint"
      meth "Point"
  in
  Helpers.log_generated_c_code name code;
  let c_name = "ml_gtk_point_" ^ name in
  C_ast.find_function (C_parser.parse_c_code code) c_name
  |> Helpers.assert_some_value c_name

let test_method_stubs () =
  let check_stub name ~params ~calls =
    let func = stub name in
    check Alcotest.int (name ^ " arguments") params (C_ast.get_param_count func);
    check_calls func calls
  in
  check_stub "scale" ~params:2
    ~calls:[ ("GtkPoint_val", true); ("GtkPoint_copy_to_ml", true) ];
  check_stub "init" ~params:1
    ~calls:[ ("GtkPoint_val", false); ("GtkPoint_copy_to_ml", true) ];
  check_stub "parse" ~params:1
    ~calls:[ ("GtkPoint_val", false); ("Val_bool", false) ];
  check_stub "get_length" ~params:1
    ~calls:[ ("GtkPoint_val", true); ("GtkPoint_copy_to_ml", false) ]

(* ---------- OCaml modules ------------------------------------------ *)

let print_type = Fmt.str "%a" Ppxlib.Pprintast.core_type

let interface (record : gir_record) =
  Gir_gen_lib.Generate.Ml_interface.generate_ml_interface ~ctx
    ~output_mode:Interface ~class_name:record.record_name ~class_doc:None
    ~c_type:record.c_type ~parent_chain:[] ~constructors:None
    ~methods:record.methods ~properties:[]
    ~entity_kind:Gir_gen_lib.Generate.Filtering.Record ()
  |> Ml_ast_helpers.parse_interface

let field_types (declaration : Ppxlib.type_declaration) =
  match declaration.ptype_kind with
  | Ptype_record labels ->
      List.map
        (fun (label : Ppxlib.label_declaration) ->
          (label.pld_name.txt, print_type label.pld_type))
        labels
  | Ptype_abstract | Ptype_variant _ | Ptype_open ->
      Alcotest.fail "t is not a record"

let type_t signature =
  Ml_ast_helpers.find_type_declaration_sig signature "t"
  |> Helpers.assert_some_value "t"

let value_type signature name =
  (Ml_ast_helpers.find_value_declaration_sig signature name
  |> Helpers.assert_some_value name)
    .pval_type |> print_type

let external_type signature name =
  (Ml_ast_helpers.find_external_sig signature name
  |> Helpers.assert_some_value name)
    .pval_type |> print_type

let test_layer1_type () =
  let signature = interface mixed in
  check_roles "fields"
    [
      ("count", "int");
      ("origin", "Point.t");
      ("axes", "float array");
      ("is_set", "bool");
      ("level", "int");
      ("is_new", "bool");
    ]
    (field_types (type_t signature));
  check string_ "make"
    "count:int ->\n\
    \  origin:Point.t ->\n\
    \    axes:float array -> is_set:bool -> level:int -> ?is_new:bool -> unit \
     -> t"
    (value_type signature "make");
  check string_ "make without optional fields" "x:float -> y:float -> t"
    (value_type (interface point) "make")

let test_layer1_methods () =
  let signature = interface (refined [ scale; init; parse; get_length ]) in
  List.iter
    (fun (name, expected) ->
      check string_ name expected (external_type signature name))
    [
      ("scale", "t -> float -> t");
      ("init", "float -> t");
      ("parse", "string -> t option");
      ("get_length", "t -> float");
    ]

let test_layer2_shares_the_type () =
  let widget =
    make_gir_param ~param_name:"widget"
      ~param_type:(make_gir_type ~name:"Widget" ~c_type:"GtkWidget*" ())
      ()
  in
  let record =
    refined [ meth ~instance_is_const:true ~parameters:[ widget ] "attach" ]
  in
  let ctx = { ctx with records = [ record ] } in
  let signature =
    Gir_gen_lib.Generate.Layer2_record.generate_interface ~ctx
      (entity_of_record record)
    |> Ml_ast_helpers.parse_interface
  in
  let declaration = type_t signature in
  check_roles "fields"
    [ ("x", "float"); ("y", "float") ]
    (field_types declaration);
  check (Alcotest.option string_) "the layer 1 type" (Some "Raw.Point.t")
    (Option.map print_type declaration.ptype_manifest)

(* ---------- context ------------------------------------------------ *)

let context ~records ~classes =
  let context, _, _ =
    Gir_gen_lib.Namespace_loader.build_generation_context
      ~namespace:ctx.namespace ~repository:ctx.repository ~classes
      ~interfaces:[] ~enums:[] ~bitfields:[] ~records ~constants:[]
      ~cross_references:StringMap.empty
  in
  context

let test_property_is_an_option () =
  let property name prop_type =
    make_gir_property ~prop_name:name ~prop_type ()
  in
  let cls =
    make_gir_class ~class_name:"Widget" ~c_type:"GtkWidget"
      ~properties:
        [ property "spot" (pointer_to point); property "size" gint_type ]
      ()
  in
  let context = context ~records:[ point ] ~classes:[ cls ] in
  let cls = Helpers.assert_head "class" context.classes in
  check
    Alcotest.(list (pair string bool))
    "nullable"
    [ ("spot", true); ("size", false) ]
    (List.map
       (fun (p : gir_property) -> (p.prop_name, p.prop_type.nullable))
       cls.properties)

let test_layer2_property_methods () =
  let accessors prop_type : Gir_gen_lib.Generate.Emitted_members.accessors =
    {
      prop = make_gir_property ~prop_name:"spot" ~prop_type ();
      getter = true;
      setter = true;
    }
  in
  let nullable (gir_type : gir_type) = { gir_type with nullable = true } in
  let widget = make_gir_type ~name:"Widget" ~c_type:"GtkWidget*" () in
  let method_types prop_type =
    let methods =
      Gir_gen_lib.Generate.Class_gen_property.generate_property_signatures ~ctx
        ~class_name:"Overlay" ~current_layer2_module:"Overlay"
        ~same_cluster_classes:[] (accessors prop_type)
    in
    let signature =
      Ml_ast_helpers.parse_interface
        (Fmt.str "class type c = object\n%s\nend" methods)
    in
    let class_type =
      Ml_ast_helpers.find_class_type_declaration signature "c"
      |> Helpers.assert_some_value "c"
    in
    let type_of name =
      Ml_ast_helpers.find_method_in_class_type class_type.pci_expr name
      |> Option.map Ml_ast_helpers.get_method_type_from_class_type_field
      |> Option.join
      |> Helpers.assert_some_value name
      |> print_type
    in
    (type_of "spot", type_of "set_spot")
  in
  let check_types = check Alcotest.(pair string string) in
  check_types "record"
    ("Point.t option", "Point.t option -> unit")
    (method_types (nullable (pointer_to point)));
  check_types "object"
    ("Widget.widget_t option", "Widget.widget_t option -> unit")
    (method_types (nullable widget))

(* ---------- signals ------------------------------------------------ *)

let signal ?(return_type = gboolean_type) ?nullable ?(direction = Out)
    ?(caller_allocates = true) () =
  make_gir_signal ~signal_name:"get-spot" ~return_type
    ~sig_parameters:
      [
        make_gir_param ~param_name:"index" ~param_type:gint_type ();
        make_gir_param ~param_name:"spot" ~param_type:(pointer_to point)
          ?nullable ~direction ~caller_allocates ();
      ]
    ()

let classify = Gir_gen_lib.Generate.Signal_gen.classify ~ctx

let handler_type signal =
  match classify signal with
  | Error reason -> Alcotest.fail reason
  | Ok emission ->
      Gir_gen_lib.Generate.Signal_gen.l1_callback_type ~current_class:"Overlay"
        emission

let test_signal_that_passes_a_record () =
  check string_ "handler" "index:int -> spot:Point.t -> unit"
    (handler_type (signal ~return_type:void_type ~direction:In ()));
  check bool_ "NULL could not be told from a record" true
    (Result.is_error
       (classify
          (signal ~return_type:void_type ~direction:In ~nullable:true ())))

let test_signal_that_fills_a_record () =
  check string_ "the handler returns the record" "index:int -> Point.t option"
    (handler_type (signal ()));
  let is_unsupported signal = Result.is_error (classify signal) in
  check bool_ "without a result that says it was filled" true
    (is_unsupported (signal ~return_type:void_type ()));
  check bool_ "a struct the caller does not allocate" true
    (is_unsupported (signal ~caller_allocates:false ()));
  let emission =
    Result.to_option (classify (signal ()))
    |> Helpers.assert_some_value "get-spot"
  in
  let binding =
    Gir_gen_lib.Generate.Signal_gen.emit_l1_let ~current_class:"Overlay"
      emission
    |> Ml_ast_helpers.parse_implementation
    |> Fun.flip Ml_ast_helpers.find_let_binding "on_get_spot"
    |> Helpers.assert_some_value "on_get_spot"
  in
  check
    Alcotest.(list int)
    "only the index is read" [ 1 ]
    (Ml_ast_helpers.collect_closure_nth_positions binding.pvb_expr);
  let doc =
    Gir_gen_lib.Generate.Signal_gen.emit_l1_val
      ~refs:(Gir_gen_lib.Generate.Doc_resolve.no_links ~namespace:"Gtk")
      ~current_class:"Overlay" emission
    |> Ml_ast_helpers.parse_interface
    |> Fun.flip Ml_ast_helpers.find_value_declaration_sig "on_get_spot"
    |> Helpers.assert_some_value "on_get_spot"
    |> fun (value : Ppxlib.value_description) ->
    Ml_ast_helpers.doc_of_attributes value.pval_attributes
    |> Helpers.assert_some_value "doc"
  in
  check bool_ "the doc says so" true
    (Helpers.string_contains doc "returns the value of [spot]");
  check bool_ "fills in the struct it was passed" true
    (Helpers.string_contains
       (Fmt.str "%a" Ppxlib.Pprintast.expression binding.pvb_expr)
       "Option.iter (Point.set_closure_arg argv ~pos:2)")

(* ---------- loading ------------------------------------------------ *)

let test_versioned_field_needs_a_default () =
  let gir =
    Helpers.wrap_namespace
      {|<record name="Late" c:type="GtkLate">
          <field name="x" version="4.10" writable="1">
            <type name="gint" c:type="gint"/>
          </field>
        </record>|}
  in
  let file = Filename.temp_file "value_record" ".gir" in
  Helpers.create_gir_file file gir;
  let result =
    Fun.protect
      ~finally:(fun () -> Helpers.delete_if_exists file)
      (fun () -> Gir_gen_lib.Namespace_loader.load ~reference_files:[] file)
  in
  match result with
  | Error (Missing_field_default { record = "Late"; field = "x" }) -> ()
  | Error error ->
      Alcotest.fail (Gir_gen_lib.Namespace_loader.format_error error)
  | Ok _ -> Alcotest.fail "a versioned field without a default was accepted"

let tests =
  let case name f = Alcotest.test_case name `Quick f in
  [
    case "Public plain data becomes a record" test_which_records;
    case "All-float record is a float block" test_flat_record_converters;
    case "Each field shape is converted" test_mixed_record_converters;
    case "Integers are range checked" test_integer_ranges;
    case "Missing field reads as its default"
      test_missing_field_reads_as_its_default;
    case "Default must fit the field" test_default_must_fit_the_field;
    case "GValue stubs" test_gvalue_stubs;
    case "Method roles" test_method_roles;
    case "Initialisers replace alloc" test_alloc_is_hidden_by_initialisers;
    case "Method stubs" test_method_stubs;
    case "Layer 1 type" test_layer1_type;
    case "Layer 1 methods" test_layer1_methods;
    case "Layer 2 shares the type" test_layer2_shares_the_type;
    case "Property is an option" test_property_is_an_option;
    case "Layer 2 property methods" test_layer2_property_methods;
    case "Signal that passes a record" test_signal_that_passes_a_record;
    case "Signal that fills in a record" test_signal_that_fills_a_record;
    case "Versioned field needs a default" test_versioned_field_needs_a_default;
  ]
