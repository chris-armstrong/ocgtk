(* Record type support tests *)

open Helpers

let record_gir =
  wrap_namespace
    {|
    <record name="TestRecord" c:type="GtkTestRecord" glib:type-name="GtkTestRecord" glib:get-type="gtk_test_record_get_type">
      <field name="width"><type name="gint" c:type="gint"/></field>
    </record>
    <record name="OpaqueRec" c:type="GtkOpaqueRec" disguised="1"/>
    <class name="RecordUser" c:type="GtkRecordUser" parent="Widget">
      <constructor name="new" c:identifier="gtk_record_user_new"/>
      <method name="set_boxed" c:identifier="gtk_record_user_set_boxed">
        <return-value><type name="none" c:type="void"/></return-value>
        <parameters>
          <parameter name="value"><type name="TestRecord" c:type="GtkTestRecord*"/></parameter>
        </parameters>
      </method>
      <method name="get_boxed" c:identifier="gtk_record_user_get_boxed">
        <return-value><type name="TestRecord" c:type="GtkTestRecord*"/></return-value>
      </method>
      <method name="get_nullable_boxed" c:identifier="gtk_record_user_get_nullable_boxed">
        <return-value><type name="TestRecord" c:type="GtkTestRecord*" nullable="1"/></return-value>
      </method>
      <method name="set_nullable_boxed" c:identifier="gtk_record_user_set_nullable_boxed">
        <return-value><type name="none" c:type="void"/></return-value>
        <parameters>
          <parameter name="value" nullable="1"><type name="TestRecord" c:type="GtkTestRecord*"/></parameter>
        </parameters>
      </method>
      <property name="opaque-prop" readable="1" writable="1">
        <type name="OpaqueRec" c:type="GtkOpaqueRec*" nullable="1"/>
      </property>
    </class>
|}

let test_record_support () =
  (* Write GIR file first so we can also parse it directly below *)
  let test_gir = "/tmp/test_record_gen.gir" in
  create_gir_file test_gir record_gir;
  let _, _, classes, _, _, _, records, _ =
    Gir_gen_lib.Parse.Gir_parser.parse_gir_file test_gir []
  in
  assert_true "Should parse two records" (List.length records = 2);
  assert_true "Should parse RecordUser class"
    (List.exists
       (fun (c : Gir_gen_lib.Types.gir_class) -> c.class_name = "RecordUser")
       classes);

  let output_dir =
    run_integration_test ~gir_content:record_gir ~class_names:[ "RecordUser" ]
      ~test_name:"record_gen" ()
  in
  let c_file = stub_c_file output_dir "RecordUser" in
  assert_true "RecordUser C file should be created" (file_exists c_file);
  let c_content = read_file c_file in
  let c_functions = C_parser.parse_c_code c_content in

  assert_true "Should copy the borrowed GtkTestRecord"
    (List.exists
       (fun (f : C_ast.c_function) ->
         C_validation.uses_correct_return_macro f "GtkTestRecord_copy_to_ml")
       c_functions);
  assert_true "Should use GtkTestRecord_val conversion"
    (List.exists
       (fun (f : C_ast.c_function) ->
         C_validation.calls_c_function f "GtkTestRecord_val")
       c_functions);

  let mli = mli_file output_dir "record_user" in
  assert_true "record_user.mli should be created" (file_exists mli)

let test_non_opaque_record_functions () =
  let gir_content =
    wrap_namespace
      {|
    <record name="WidgetClass" c:type="GtkWidgetClass">
      <field name="parent_class">
        <type name="GObject.InitiallyUnownedClass" c:type="GInitiallyUnownedClass"/>
      </field>
      <method name="set_template" c:identifier="gtk_widget_class_set_template">
        <return-value><type name="none" c:type="void"/></return-value>
        <parameters>
          <parameter name="template_bytes"><type name="GLib.Bytes" c:type="GBytes*"/></parameter>
        </parameters>
      </method>
    </record>
  |}
  in
  let output_dir =
    run_integration_test ~gir_content ~class_names:[ "WidgetClass" ]
      ~test_name:"non_opaque_record" ()
  in
  let header_file =
    Filename.concat (raw_generated_dir output_dir) "gtk_decls.h"
  in
  assert_true "gtk_decls.h should exist" (file_exists header_file);
  let header_content = read_file header_file in

  (* Forward declarations exist for GtkWidgetClass_val and GtkWidgetClass_adopt_to_ml *)
  C_validation.assert_forward_decl_exists header_content "GtkWidgetClass_val" "";
  C_validation.assert_forward_decl_exists header_content
    "GtkWidgetClass_adopt_to_ml" "";
  (* No macro definition for non-opaque records *)
  C_validation.assert_forward_decl_not_exists header_content "GtkWidgetClass("
    "#define "

let test_non_opaque_vs_opaque_records () =
  let gir_content =
    wrap_namespace
      {|
    <record name="OpaqueRecord" c:type="GtkOpaqueRecord" disguised="1">
      <method name="new" c:identifier="gtk_opaque_record_new">
        <return-value><type name="OpaqueRecord" c:type="GtkOpaqueRecord*"/></return-value>
      </method>
    </record>
    <record name="NonOpaqueRecord" c:type="GtkNonOpaqueRecord">
      <field name="value"><type name="gint" c:type="gint"/></field>
      <method name="new" c:identifier="gtk_non_opaque_record_new">
        <return-value><type name="NonOpaqueRecord" c:type="GtkNonOpaqueRecord*"/></return-value>
      </method>
    </record>
  |}
  in
  let output_dir =
    run_integration_test ~gir_content
      ~class_names:[ "OpaqueRecord"; "NonOpaqueRecord" ]
      ~test_name:"opaque_vs_non_opaque" ()
  in
  let header_file =
    Filename.concat (raw_generated_dir output_dir) "gtk_decls.h"
  in
  let header_content = read_file header_file in

  C_validation.assert_forward_decl_exists header_content "GtkOpaqueRecord_val"
    "";
  C_validation.assert_forward_decl_exists header_content
    "GtkOpaqueRecord_adopt_to_ml" "";
  C_validation.assert_forward_decl_exists header_content
    "GtkNonOpaqueRecord_val" "";
  C_validation.assert_forward_decl_exists header_content
    "GtkNonOpaqueRecord_adopt_to_ml" ""

let test_non_opaque_record_in_property () =
  let gir_content =
    wrap_namespace
      {|
    <record name="Rectangle" c:type="GtkRectangle" glib:type-name="GtkRectangle" glib:get-type="gtk_rectangle_get_type">
      <field name="x"><type name="gint" c:type="gint"/></field>
      <field name="y"><type name="gint" c:type="gint"/></field>
      <field name="width"><type name="gint" c:type="gint"/></field>
      <field name="height"><type name="gint" c:type="gint"/></field>
    </record>
    <class name="RectWidget" c:type="GtkRectWidget" parent="GObject.Object">
      <constructor name="new" c:identifier="gtk_rect_widget_new"/>
      <property name="bounds" readable="1" writable="1">
        <type name="Rectangle" c:type="GtkRectangle*"/>
      </property>
    </class>
  |}
  in
  let output_dir =
    run_integration_test ~gir_content ~class_names:[ "RectWidget" ]
      ~test_name:"non_opaque_prop" ()
  in
  let c_file = stub_c_file output_dir "RectWidget" in
  let c_content = read_file c_file in
  let c_functions = C_parser.parse_c_code c_content in

  (* The converter is an argument of the macro that handles NULL. *)
  let converts name ~macro ~converter =
    let func = C_ast.find_function c_functions name |> assert_some_value name in
    assert_true
      (Fmt.str "%s should use %s with %s" name macro converter)
      (List.exists
         (function
           | C_ast.VarDecl (_, _, Some (C_ast.Call (callee, args)))
           | Assign (_, Call (callee, args))
           | VarDecl (_, _, Some (Macro (callee, args)))
           | Assign (_, Macro (callee, args)) ->
               String.equal callee macro
               && List.exists
                    (fun arg -> C_ast.expr_uses_var arg converter)
                    args
           | VarDecl _ | Assign _ | Return _ | ExprStmt _ | IfStmt _ | Empty ->
               false)
         func.body)
  in
  converts "ml_gtk_rect_widget_get_bounds" ~macro:"Val_option"
    ~converter:"GtkRectangle_copy_to_ml";
  converts "ml_gtk_rect_widget_set_bounds" ~macro:"Option_val"
    ~converter:"GtkRectangle_val"

let versioned_record_gir =
  wrap_namespace
    {|
    <record name="VersionedRec" c:type="GtkVersionedRec" version="4.14" glib:type-name="GtkVersionedRec" glib:get-type="gtk_versioned_rec_get_type">
      <field name="width"><type name="gint" c:type="gint"/></field>
    </record>
|}

let test_versioned_record_get_type_has_fallback () =
  let output_dir =
    run_integration_test ~gir_content:versioned_record_gir
      ~class_names:[ "VersionedRec" ] ~test_name:"versioned_record" ()
  in
  let c_content = read_file (stub_c_file output_dir "VersionedRec") in
  let get_type_stubs =
    C_parser.parse_c_code c_content
    |> List.filter (fun (f : C_ast.c_function) ->
        String.equal f.name "ml_gtk_versioned_rec_get_type")
  in
  assert_true "get_type stub defined in both #if branches"
    (List.length get_type_stubs = 2);
  assert_true "one get_type stub calls the GType function"
    (List.exists
       (fun f -> C_validation.calls_c_function f "gtk_versioned_rec_get_type")
       get_type_stubs);
  (* The test C parser reads the [>=] in the message as an assignment, so the
     fallback's call is checked as text. *)
  assert_true "the other get_type stub fails at run time"
    (String.split_on_char '\n' c_content
    |> List.exists (fun line ->
        String.equal (String.trim line)
          "caml_failwith(\"VersionedRec requires GTK >= 4.14\");"))

let tests =
  [
    Alcotest.test_case "Record type support" `Quick test_record_support;
    Alcotest.test_case "Versioned record get_type has fallback" `Quick
      test_versioned_record_get_type_has_fallback;
    Alcotest.test_case "Non-opaque record functions" `Quick
      test_non_opaque_record_functions;
    Alcotest.test_case "Opaque vs non-opaque records" `Quick
      test_non_opaque_vs_opaque_records;
    Alcotest.test_case "Non-opaque record in property" `Quick
      test_non_opaque_record_in_property;
  ]
