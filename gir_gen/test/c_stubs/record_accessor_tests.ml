(* Accessors of records that are C pointers: which fields have them, what an
   override unlocks, and how each kind of field is read and replaced. *)

open Gir_gen_lib.Types
open Type_factory
module Accessors = Gir_gen_lib.Generate.Record_accessors
module C_stubs = Gir_gen_lib.Generate.C_stub_record_accessors
module Loader = Gir_gen_lib.Namespace_loader

let bool_ = Alcotest.bool
let string_ = Alcotest.string
let check = Alcotest.check

let field ?field_non_null ?field_default ?field_version ?field_readonly
    ?field_length ?is_private name field_type =
  make_gir_record_field ~field_name:name ~field_type ?field_non_null
    ?field_default ?field_version ?field_readonly ?field_length ?is_private ()

let pointer name =
  make_gir_type ~name ~c_type:("Gtk" ^ name ^ "*") ~nullable:false ()

let array ?length element_type =
  make_gir_type ~name:"array" ~c_type:"void*"
    ~array:(make_gir_array ?length ~element_type ())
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

let run_fields =
  [
    field "count" gint_type;
    field "name" ~field_non_null:true utf8_type;
    field "path" (pointer "Path");
    field "n_points" gint_type;
    field "points" ~field_length:"n_points"
      (array ~length:3 (make_gir_type ~name:"Point" ~c_type:"GtkPoint" ()));
    field "offsets" ~field_length:"n_points" ~field_readonly:true
      (make_gir_type ~name:"gint" ~c_type:"int*" ());
    field "late" ~field_version:"4.10" ~field_default:"7" gint_type;
    field "owner" ~field_readonly:true (pointer "Widget");
    field "data" (make_gir_type ~name:"gpointer" ~c_type:"gpointer" ());
    field "secret" ~is_private:true gint_type;
  ]

let run ?deep_copy ?methods ?(fields = run_fields) () =
  make_gir_record ~record_name:"Run" ~c_type:"GtkRun"
    ~glib_get_type:"gtk_run_get_type" ?deep_copy ?methods ~fields ()

let ctx_of record =
  {
    (Helpers.create_test_context ()) with
    records = [ point; path; record ];
    classes = [ widget ];
  }

let accessors_of record =
  Accessors.find ~ctx:(ctx_of record) ~c_type:record.c_type

let names select record = List.filter_map select (accessors_of record).accessors
let getters = names (fun (a : Accessors.accessor) -> a.getter)
let setters = names (fun (a : Accessors.accessor) -> a.setter)
let names_ = Alcotest.(list string)

let ref_methods =
  List.map
    (fun name ->
      make_void_method ~method_name:name ~c_identifier:("gtk_run_" ^ name) ())
    [ "ref"; "unref" ]

(* ---------- which fields ------------------------------------------- *)

let test_shallow_copy () =
  let record = run () in
  check names_ "nothing that points elsewhere"
    [ "count"; "n_points"; "late" ]
    (getters record);
  check names_ "no setter" [] (setters record)

let all_getters =
  [ "count"; "name"; "path"; "points"; "offsets"; "late"; "owner" ]

let test_deep_copy () =
  let record = run ~deep_copy:true () in
  check names_ "all that can be converted, without the length" all_getters
    (getters record);
  check names_ "all but the readonly ones"
    [ "set_count"; "set_name"; "set_path"; "set_points"; "set_late" ]
    (setters record);
  let { Accessors.has_update; has_copy; has_make; _ } = accessors_of record in
  check bool_ "update" true has_update;
  check bool_ "copy" true has_copy;
  check bool_ "make would leave some fields NULL" false has_make

let test_make_needs_a_setter_for_every_field () =
  let has_make fields =
    (accessors_of (run ~deep_copy:true ~fields ())).has_make
  in
  let count = field "count" gint_type in
  check bool_ "all have one" true
    (has_make [ count; field "path" (pointer "Path") ]);
  check bool_ "private field" false
    (has_make [ count; field "secret" ~is_private:true gint_type ])

let test_reference_counted () =
  let fields = field "ref_count" gint_type :: run_fields in
  let record = run ~methods:ref_methods ~fields () in
  check names_ "all but the count" all_getters (getters record);
  check names_ "shared, so no setter" [] (setters record)

let test_method_keeps_its_name () =
  let methods =
    [ make_int_method ~method_name:"count" ~c_identifier:"gtk_run_count" () ]
  in
  let record = run ~methods () in
  check names_ "no second [count]" [ "n_points"; "late" ] (getters record)

(* ---------- C stubs ------------------------------------------------ *)

let stubs record =
  let buf = Buffer.create 1024 in
  C_stubs.emit_stubs ~ctx:(ctx_of record) ~buf (entity_of_record record);
  let code = Buffer.contents buf in
  Helpers.log_generated_c_code "Run" code;
  code

let stub_calls code name callees =
  let stub =
    C_ast.find_function (C_parser.parse_c_code code) name
    |> Helpers.assert_some_value name
  in
  List.iter
    (fun callee ->
      check bool_
        (name ^ " calls " ^ callee)
        true
        (C_ast.function_calls_function stub callee))
    callees

(* The C parser reads neither conditional expressions nor loops. *)
let check_contains code =
  List.iter (fun line ->
      check bool_ line true (Helpers.string_contains code line))

let test_stubs () =
  let code = stubs (run ~deep_copy:true ()) in
  stub_calls code "ml_gtk_run_field_get_name"
    [ "ml_check_non_null"; "caml_copy_string" ];
  stub_calls code "ml_gtk_run_field_set_count" [ "ml_int_in_range" ];
  stub_calls code "ml_gtk_run_field_set_name" [ "g_strdup"; "g_free" ];
  stub_calls code "ml_gtk_run_field_set_points" [ "ml_check_array_length" ];
  stub_calls code "ml_gtk_run_field_copy" [ "GtkRun_copy_to_ml" ];
  check_contains code
    [
      "int length = ptr->points == NULL ? 0 : MAX(0, (int)ptr->n_points);";
      "Store_field(item, i, GtkPoint_copy_to_ml(&ptr->points[i]));";
      "Store_field(item, i, Val_int(ptr->offsets[i]));";
      "GtkPath *copy = Option_val(val, GtkPath_copy_from_ml, NULL);";
      "if (ptr->path != NULL) g_boxed_free(gtk_path_get_type(), \
       (gpointer)ptr->path);";
      "#else\n  result = Val_long(7);\n#endif";
    ]

let test_reference_array () =
  let fields = [ field "paths" (array (pointer "Path")) ] in
  let record = run ~methods:ref_methods ~fields () in
  check_contains (stubs record)
    [
      "while (ptr->paths != NULL && ptr->paths[length] != NULL) length++;";
      "Store_field(item, i, GtkPath_copy_to_ml(ptr->paths[i]));";
    ]

let test_unsupported_setter_is_refused () =
  let fields = [ field "owner" (pointer "Widget") ] in
  match stubs (run ~deep_copy:true ~fields ()) with
  | exception Failure _ -> ()
  | (_ : string) -> Alcotest.fail "a setter for a GObject was generated"

(* ---------- OCaml modules ------------------------------------------ *)

let types_of signature names =
  List.map
    (fun name ->
      let value =
        Ml_ast_helpers.find_value_declaration_sig signature name
        |> Helpers.assert_some_value name
      in
      (name, Fmt.str "%a" Ppxlib.Pprintast.core_type value.pval_type))
    names

let types_ = Alcotest.(list (pair string string))

let test_layer1 () =
  let record = run ~deep_copy:true () in
  let generate output_mode =
    Gir_gen_lib.Generate.Ml_interface.generate_ml_interface ~ctx:(ctx_of record)
      ~output_mode ~class_name:"Run" ~class_doc:None ~c_type:"GtkRun"
      ~parent_chain:[] ~constructors:None ~methods:[] ~properties:[]
      ~entity_kind:Gir_gen_lib.Generate.Filtering.Record ()
  in
  let expected =
    [
      ("name", "t -> string");
      ("path", "t -> Path.t option");
      ("points", "t -> Point.t array");
      ("offsets", "t -> int array");
      ("owner", "t -> Widget.t option");
      ("set_path", "t -> Path.t option -> unit");
      ( "update",
        "?count:int ->\n\
        \  ?name:string ->\n\
        \    ?path:Path.t option -> ?points:Point.t array -> ?late:int -> t -> \
         unit" );
      ("copy", "t -> t");
    ]
  in
  let squash =
    List.map (fun (n, t) ->
        (n, Re.replace_string (Re.compile (Re.rep1 Re.space)) ~by:" " t))
  in
  check types_ "interface" (squash expected)
    (types_of
       (Ml_ast_helpers.parse_interface (generate Interface))
       (List.map fst expected)
    |> squash);
  let (_ : Ppxlib.structure) =
    Ml_ast_helpers.parse_implementation (generate Implementation)
  in
  ()

let test_layer2_getter_returns_an_object () =
  let record = run ~deep_copy:true () in
  let signature =
    Gir_gen_lib.Generate.Layer2_record.generate_interface ~ctx:(ctx_of record)
      (entity_of_record record)
    |> Ml_ast_helpers.parse_interface
  in
  check types_ "types"
    [
      ("owner", "t -> Widget.widget_t option");
      ("path", "t -> Raw.Path.t option");
    ]
    (types_of signature [ "owner"; "path" ])

(* ---------- loading ------------------------------------------------ *)

let with_temp_file suffix content f =
  let file = Filename.temp_file "record_accessors" suffix in
  Helpers.create_gir_file file content;
  Fun.protect
    ~finally:(fun () -> Helpers.delete_if_exists file)
    (fun () -> f file)

let load ~overrides record_body =
  let gir =
    Helpers.wrap_namespace
      (Fmt.str
         {|<record name="Run" c:type="GtkRun" glib:type-name="GtkRun"
               glib:get-type="gtk_run_get_type">%s</record>|}
         record_body)
  in
  with_temp_file ".gir" gir @@ fun gir_file ->
  with_temp_file ".sexp" (Fmt.str "(overrides (library \"Gtk\") %s)" overrides)
  @@ fun overrides_file ->
  Loader.load ~overrides_file ~reference_files:[] gir_file

let counted_fields =
  {|<field name="skipped" writable="1">
      <type name="gpointer" c:type="gpointer"/>
    </field>
    <field name="n_items" writable="1"><type name="gint" c:type="int"/></field>
    <field name="items" writable="1">
      <array length="1" zero-terminated="0" c:type="int*">
        <type name="gint" c:type="int"/>
      </array>
    </field>|}

let test_length_survives_an_ignored_field () =
  match
    load counted_fields
      ~overrides:"(record Run (ownership deep) (field skipped (ignore)))"
  with
  | Error error -> Alcotest.fail (Loader.format_error error)
  | Ok { ctx; _ } ->
      check names_ "getters" [ "items" ]
        (List.filter_map
           (fun (a : Accessors.accessor) -> a.getter)
           (Accessors.find ~ctx ~c_type:"GtkRun").accessors)

let ref_method_elements =
  {|<method name="ref" c:identifier="gtk_run_ref">
      <return-value transfer-ownership="full"><type name="Run" c:type="GtkRun*"/></return-value>
    </method>
    <method name="unref" c:identifier="gtk_run_unref">
      <return-value transfer-ownership="none"><type name="none" c:type="void"/></return-value>
    </method>|}

let test_overrides_without_effect () =
  List.iter
    (fun (reason, body, overrides, expected) ->
      match load body ~overrides with
      | Error (Override_without_effect { subject; _ }) ->
          check string_ reason expected subject
      | Error error -> Alcotest.fail (Loader.format_error error)
      | Ok _ -> Alcotest.failf "%s was accepted" reason)
    [
      ( "deep on a reference counted record",
        counted_fields ^ ref_method_elements,
        "(record Run (ownership deep))",
        "Run" );
      ( "deep on plain data",
        {|<field name="x"><type name="gint" c:type="int"/></field>|},
        "(record Run (ownership deep))",
        "Run" );
      ( "readonly without setters",
        counted_fields,
        "(record Run (field items (readonly)))",
        "Run.items" );
      ( "length in a field that is not there",
        counted_fields,
        "(record Run (ownership deep) (field items (length count)))",
        "Run.items" );
    ]

let test_versioned_field_needs_a_default () =
  match
    load counted_fields
      ~overrides:"(record Run (field n_items (version \"4.10\")))"
  with
  | Error (Missing_field_default { record = "Run"; field = "n_items" }) -> ()
  | Error error -> Alcotest.fail (Loader.format_error error)
  | Ok _ -> Alcotest.fail "a versioned field without a default was accepted"

let tests =
  let case name f = Alcotest.test_case name `Quick f in
  [
    case "Copy that may be shallow" test_shallow_copy;
    case "Deep copy" test_deep_copy;
    case "make needs a setter for every field"
      test_make_needs_a_setter_for_every_field;
    case "Reference counted record" test_reference_counted;
    case "Method keeps its name" test_method_keeps_its_name;
    case "Stubs for each kind of field" test_stubs;
    case "Array of references" test_reference_array;
    case "Unsupported setter is refused" test_unsupported_setter_is_refused;
    case "Layer 1 module" test_layer1;
    case "Layer 2 getter returns an object" test_layer2_getter_returns_an_object;
    case "Length survives an ignored field"
      test_length_survives_an_ignored_field;
    case "Overrides without effect" test_overrides_without_effect;
    case "Versioned field needs a default" test_versioned_field_needs_a_default;
  ]
