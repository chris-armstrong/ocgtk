(* Layer 2: Signal_marshaller unit tests.
   Verifies that Signal_marshaller.classify maps GIR types to the correct
   Supported/Unsupported result, ocaml_type string, and getter/setter
   expression substrings.  Tests use Type_factory to build gir_type and
   generation_context values directly — no GIR XML parsing. *)

open Containers
open Gir_gen_lib.Types

(* ========================================================================= *)
(* Assertion helpers                                                          *)
(* ========================================================================= *)

(** [assert_supported ~label result f] fails the test if [result] is
    [Unsupported], otherwise calls [f] with the marshaller. *)
let assert_supported ~label result f =
  match result with
  | Gir_gen_lib.Generate.Signal_marshaller.Unsupported reason ->
      Alcotest.failf "%s: expected Supported but got Unsupported %S" label
        reason
  | Gir_gen_lib.Generate.Signal_marshaller.Supported m -> f m

(** [assert_unsupported ~label result expected_substring] fails if [result] is
    [Supported] or if the reason does not contain [expected_substring]. *)
let assert_unsupported ~label result expected_substring =
  match result with
  | Gir_gen_lib.Generate.Signal_marshaller.Supported m ->
      Alcotest.failf "%s: expected Unsupported but got Supported {type=%S}"
        label m.ocaml_type
  | Gir_gen_lib.Generate.Signal_marshaller.Unsupported reason ->
      if not (String.mem ~sub:expected_substring reason) then
        Alcotest.failf
          "%s: Unsupported reason %S does not contain expected substring %S"
          label reason expected_substring

(* ========================================================================= *)
(* Shared test context builders                                               *)
(* ========================================================================= *)

(** Base Gtk-namespace context with no entities. *)
let gtk_ctx () =
  Type_factory.make_generation_context
    ~namespace:
      (Type_factory.make_gir_namespace ~namespace_name:"Gtk"
         ~namespace_version:"4.0" ~namespace_shared_library:"libgtk-4.so.1"
         ~namespace_c_identifier_prefixes:"Gtk"
         ~namespace_c_symbol_prefixes:"gtk" ())
    ()

(** Gtk context with Orientation enum. *)
let gtk_ctx_with_orientation () =
  let orientation_enum =
    Type_factory.make_gir_enum ~enum_name:"Orientation"
      ~enum_c_type:"GtkOrientation"
      ~members:
        [
          Type_factory.make_gir_enum_member ~member_name:"HORIZONTAL"
            ~member_value:0 ~c_identifier:"GTK_ORIENTATION_HORIZONTAL" ();
          Type_factory.make_gir_enum_member ~member_name:"VERTICAL"
            ~member_value:1 ~c_identifier:"GTK_ORIENTATION_VERTICAL" ();
        ]
      ()
  in
  Type_factory.make_generation_context
    ~namespace:
      (Type_factory.make_gir_namespace ~namespace_name:"Gtk"
         ~namespace_version:"4.0" ~namespace_shared_library:"libgtk-4.so.1"
         ~namespace_c_identifier_prefixes:"Gtk"
         ~namespace_c_symbol_prefixes:"gtk" ())
    ~enums:[ orientation_enum ] ()

(** Gtk context with a cross-namespace Gdk.ModifierType bitfield. *)
let gtk_ctx_with_gdk_modifiertype () =
  let gdk_entities =
    StringMap.empty
    |> StringMap.add "ModifierType"
         (Type_factory.make_cross_reference_entity ~cr_name:"ModifierType"
            ~cr_type:(Type_factory.make_cross_reference_type `Bitfield)
            ~cr_c_type:"GdkModifierType" ())
  in
  let cross_refs =
    Type_factory.make_cross_reference_map
      [ Helpers.make_ncr "Gdk" gdk_entities ]
  in
  { (gtk_ctx ()) with cross_references = cross_refs }

(** Gtk context with a GtkWidget class. *)
let gtk_ctx_with_widget () =
  Type_factory.make_generation_context
    ~namespace:
      (Type_factory.make_gir_namespace ~namespace_name:"Gtk"
         ~namespace_version:"4.0" ~namespace_shared_library:"libgtk-4.so.1"
         ~namespace_c_identifier_prefixes:"Gtk"
         ~namespace_c_symbol_prefixes:"gtk" ())
    ~classes:
      [
        Type_factory.make_gir_class ~class_name:"Widget" ~c_type:"GtkWidget" ();
      ]
    ()

(** Gtk context with a cross-namespace Gio.File class. *)
let gtk_ctx_with_gio_file () =
  let gio_entities =
    StringMap.empty
    |> StringMap.add "File"
         (Type_factory.make_cross_reference_entity ~cr_name:"File"
            ~cr_type:(Type_factory.make_cross_reference_type `Interface)
            ~cr_c_type:"GFile*" ())
  in
  let cross_refs =
    Type_factory.make_cross_reference_map
      [ Helpers.make_ncr "Gio" gio_entities ]
  in
  { (gtk_ctx ()) with cross_references = cross_refs }

let boxed_record ?(opaque = false) ?(copy = true) name =
  let method_ method_name =
    Type_factory.make_gir_method ~method_name
      ~c_identifier:("gtk_" ^ method_name)
      ~return_type:(Type_factory.make_gir_type ~name:"none" ~c_type:"void" ())
      ()
  in
  Type_factory.make_gir_record ~record_name:name ~c_type:("Gtk" ^ name) ~opaque
    ~glib_get_type:"gtk_record_get_type"
    ~fields:
      (if opaque then []
       else
         [
           Type_factory.make_gir_record_field ~field_name:"data"
             ~field_type:
               (Type_factory.make_gir_type ~name:"gpointer" ~c_type:"gpointer"
                  ())
             ();
         ])
    ~methods:(if copy then [ method_ "copy" ] else [ method_ "ref" ])
    ()

(** A Gtk namespace with three records: one that lists its fields, one that
    doesn't, and one that also has no [copy] method. *)
let gtk_ctx_with_records () =
  Type_factory.make_generation_context
    ~namespace:
      (Type_factory.make_gir_namespace ~namespace_name:"Gtk"
         ~namespace_version:"4.0" ~namespace_shared_library:"libgtk-4.so.1"
         ~namespace_c_identifier_prefixes:"Gtk"
         ~namespace_c_symbol_prefixes:"gtk" ())
    ~records:
      [
        boxed_record "TextIter";
        boxed_record ~opaque:true "TreePath";
        boxed_record ~opaque:true ~copy:false "CssSection";
      ]
    ()

let classify = Gir_gen_lib.Generate.Signal_marshaller.classify

(* ========================================================================= *)
(* Test cases                                                                 *)
(* ========================================================================= *)

let test_gboolean_maps_to_bool () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"gboolean" ~c_type:"gboolean" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"gboolean" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "bool" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_boolean v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_boolean v x" m.setter_expr

let test_gint_maps_to_int () =
  let ctx = gtk_ctx () in
  let gir_type = Type_factory.make_gir_type ~name:"gint" ~c_type:"gint" () in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"gint" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "int" m.ocaml_type;
  Alcotest.(check string) "getter_expr" "Gobject.Value.get_int v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_int v x" m.setter_expr

let test_guint_maps_to_int () =
  let ctx = gtk_ctx () in
  let gir_type = Type_factory.make_gir_type ~name:"guint" ~c_type:"guint" () in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"guint" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "int" m.ocaml_type;
  Alcotest.(check string) "getter_expr" "Gobject.Value.get_uint v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_uint v x" m.setter_expr

let test_gint64_maps_to_int64 () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"gint64" ~c_type:"gint64" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"gint64" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Int64.t" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_int64 v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_int64 v x" m.setter_expr

let test_gdouble_maps_to_float () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"gdouble" ~c_type:"gdouble" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"gdouble" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "float" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_double v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_double v x" m.setter_expr

let test_gfloat_maps_to_float () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"gfloat" ~c_type:"gfloat" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"gfloat" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "float" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_float v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_float v x" m.setter_expr

let test_gint16_maps_to_int () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"gint16" ~c_type:"gint16" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"gint16" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "int" m.ocaml_type;
  Alcotest.(check string) "getter_expr" "Gobject.Value.get_int v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_int v x" m.setter_expr

let test_gunichar_maps_to_int () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"gunichar" ~c_type:"gunichar" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"gunichar" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "int" m.ocaml_type;
  Alcotest.(check string) "getter_expr" "Gobject.Value.get_uint v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_uint v x" m.setter_expr

let test_gchar_star_maps_to_string () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"gchar*" ~c_type:"gchar*" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"gchar*" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "string" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_string v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_string v x" m.setter_expr

let test_utf8_maps_to_string () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"utf8" ~c_type:"const gchar*" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"utf8" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "string" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_string v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_string v x" m.setter_expr

let test_same_ns_enum_orientation () =
  let ctx = gtk_ctx_with_orientation () in
  let gir_type =
    Type_factory.make_gir_type ~name:"Orientation" ~c_type:"GtkOrientation" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"Orientation enum" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Ocgtk_enums.orientation" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr"
    "Ocgtk_enums.orientation_of_int (Gobject.Value.get_enum_int v)"
    m.getter_expr;
  Alcotest.(check string)
    "setter_expr"
    "Gobject.Value.set_enum_int v (Ocgtk_enums.orientation_to_int x)"
    m.setter_expr

let test_cross_ns_bitfield_modifiertype () =
  let ctx = gtk_ctx_with_gdk_modifiertype () in
  let gir_type =
    Type_factory.make_gir_type ~name:"Gdk.ModifierType"
      ~c_type:"GdkModifierType" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"Gdk.ModifierType bitfield" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Ocgdk_enums.modifiertype" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr"
    "Ocgdk_enums.modifiertype_of_int (Gobject.Value.get_flags_int v)"
    m.getter_expr;
  Alcotest.(check string)
    "setter_expr"
    "Gobject.Value.set_flags_int v (Ocgdk_enums.modifiertype_to_int x)"
    m.setter_expr

let test_glib_variant_maps_to_gvariant () =
  let ctx = gtk_ctx () in
  let gir_type =
    Type_factory.make_gir_type ~name:"GLib.Variant" ~c_type:"GVariant*" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"GLib.Variant" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Gvariant.t" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_variant v" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_variant v x" m.setter_expr

let test_same_ns_gobject_class () =
  let ctx = gtk_ctx_with_widget () in
  let gir_type =
    Type_factory.make_gir_type ~name:"Widget" ~c_type:"GtkWidget*" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"same-ns GObject class" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Widget.t" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_object_exn v %GTYPE%" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_object_exn v %GTYPE% x" m.setter_expr

let test_gobject_class_as_pointer () =
  let ctx = gtk_ctx_with_widget () in
  let getter ~nullable =
    let gir_type =
      Type_factory.make_gir_type ~name:"Widget" ~c_type:"gpointer" ~nullable ()
    in
    match classify ~ctx ~gir_type with
    | Supported m -> m.getter_expr
    | Unsupported reason -> Alcotest.fail reason
  in
  Alcotest.(check string)
    "getter" "Gobject.Value.get_object_pointer_exn v %GTYPE%"
    (getter ~nullable:false);
  Alcotest.(check string)
    "nullable getter" "Gobject.Value.get_object_pointer v %GTYPE%"
    (getter ~nullable:true)

let test_same_ns_gobject_class_nullable () =
  let ctx = gtk_ctx_with_widget () in
  let gir_type =
    Type_factory.make_gir_type ~name:"Widget" ~c_type:"GtkWidget*"
      ~nullable:true ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"same-ns GObject class nullable" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Widget.t option" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_object v %GTYPE%" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_object v %GTYPE% x" m.setter_expr

let test_cross_ns_gobject_gio_file () =
  let ctx = gtk_ctx_with_gio_file () in
  let gir_type =
    Type_factory.make_gir_type ~name:"Gio.File" ~c_type:"GFile*" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"cross-ns GObject class" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Ocgio_raw.File.t" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_object_exn v %GTYPE%" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_object_exn v %GTYPE% x" m.setter_expr

let test_cross_ns_gobject_gio_file_nullable () =
  let ctx = gtk_ctx_with_gio_file () in
  let gir_type =
    Type_factory.make_gir_type ~name:"Gio.File" ~c_type:"GFile*" ~nullable:true
      ()
  in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"cross-ns GObject class nullable" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Ocgio_raw.File.t option" m.ocaml_type;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_object v %GTYPE%" m.getter_expr;
  Alcotest.(check string)
    "setter_expr" "Gobject.Value.set_object v %GTYPE% x" m.setter_expr

let test_garray_is_unsupported () =
  let ctx = gtk_ctx () in
  let array_info =
    Type_factory.make_gir_array
      ~element_type:(Type_factory.make_gir_type ~name:"gint" ())
      ()
  in
  let gir_type =
    Type_factory.make_gir_type ~name:"GLib.Array" ~c_type:"GArray*"
      ~array:array_info ()
  in
  let result = classify ~ctx ~gir_type in
  assert_unsupported ~label:"GLib.Array" result "GArray not yet supported"

let classify_boxed ?nullable name =
  classify ~ctx:(gtk_ctx_with_records ())
    ~gir_type:
      (Type_factory.make_gir_type ~name
         ~c_type:("Gtk" ^ name ^ "*")
         ?nullable ())

let test_record_with_fields_is_lent () =
  assert_supported ~label:"TextIter" (classify_boxed "TextIter") @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Text_iter.t" m.ocaml_type;
  Alcotest.(check bool) "is_lent" true m.is_lent;
  Alcotest.(check string)
    "getter_expr" "Gobject.Closure.borrow_record argv" m.getter_expr

let test_opaque_record_is_copied () =
  assert_supported ~label:"TreePath" (classify_boxed "TreePath") @@ fun m ->
  Alcotest.(check string) "ocaml_type" "Tree_path.t" m.ocaml_type;
  Alcotest.(check bool) "is_lent" false m.is_lent;
  Alcotest.(check string)
    "getter_expr" "Gobject.Value.get_boxed v" m.getter_expr

let test_unsupported_records () =
  assert_unsupported ~label:"no copy method"
    (classify_boxed "CssSection")
    "CssSection";
  assert_unsupported ~label:"nullable"
    (classify_boxed ~nullable:true "TextIter")
    "TextIter"

let test_handler_of_lent_records () =
  let iter param_name =
    Type_factory.make_gir_param ~param_name
      ~param_type:
        (Type_factory.make_gir_type ~name:"TextIter" ~c_type:"GtkTextIter*" ())
      ()
  in
  let signal =
    Type_factory.make_gir_signal ~signal_name:"delete-range"
      ~return_type:(Type_factory.make_gir_type ~name:"none" ~c_type:"void" ())
      ~sig_parameters:[ iter "start"; iter "end" ]
      ()
  in
  let module Signal_gen = Gir_gen_lib.Generate.Signal_gen in
  match Signal_gen.classify ~ctx:(gtk_ctx_with_records ()) signal with
  | Error reason -> Alcotest.fail reason
  | Ok emission ->
      let binding =
        Signal_gen.emit_l1_let ~current_class:"TextBuffer" emission
        |> Ml_ast_helpers.parse_implementation
        |> Fun.flip Ml_ast_helpers.find_let_binding "on_delete_range"
        |> Helpers.assert_some_value "on_delete_range"
      in
      let code = Fmt.str "%a" Ppxlib.Pprintast.expression binding.pvb_expr in
      Helpers.check_contains code
        [
          "let start = Gobject.Closure.borrow_record argv ~pos:1 in";
          "let end_ = Gobject.Closure.borrow_record argv ~pos:2 in";
        ];
      let doc =
        Signal_gen.emit_l1_val
          ~refs:(Gir_gen_lib.Generate.Doc_resolve.no_links ~namespace:"Gtk")
          ~current_class:"TextBuffer" emission
        |> Ml_ast_helpers.parse_interface
        |> Fun.flip Ml_ast_helpers.find_value_declaration_sig "on_delete_range"
        |> Helpers.assert_some_value "on_delete_range"
        |> fun (value : Ppxlib.value_description) ->
        Ml_ast_helpers.doc_of_attributes value.pval_attributes
        |> Helpers.assert_some_value "doc"
      in
      Helpers.check_contains doc [ "[start] and [end_]"; "[Failure]" ]

let test_callback_type_is_unsupported () =
  let ctx = gtk_ctx () in
  (* A type whose name contains "Func" (case-insensitive) is treated as a
     callback by the classifier. *)
  let gir_type =
    Type_factory.make_gir_type ~name:"DestroyFunc" ~c_type:"GDestroyNotify" ()
  in
  let result = classify ~ctx ~gir_type in
  assert_unsupported ~label:"callback type" result "not supported"

let test_void_none_return () =
  let ctx = gtk_ctx () in
  let gir_type = Type_factory.make_gir_type ~name:"none" ~c_type:"void" () in
  let result = classify ~ctx ~gir_type in
  assert_supported ~label:"void/none return" result @@ fun m ->
  Alcotest.(check string) "ocaml_type" "unit" m.ocaml_type

(* ========================================================================= *)
(* Test suite                                                                 *)
(* ========================================================================= *)

let tests =
  [
    Alcotest.test_case "gboolean maps to bool" `Quick test_gboolean_maps_to_bool;
    Alcotest.test_case "gint maps to int" `Quick test_gint_maps_to_int;
    Alcotest.test_case "guint maps to int (get_uint)" `Quick
      test_guint_maps_to_int;
    Alcotest.test_case "gint64 maps to Int64.t" `Quick test_gint64_maps_to_int64;
    Alcotest.test_case "gdouble maps to float" `Quick test_gdouble_maps_to_float;
    Alcotest.test_case "gfloat maps to float (get_float)" `Quick
      test_gfloat_maps_to_float;
    Alcotest.test_case "gint16 maps to int (get_int)" `Quick
      test_gint16_maps_to_int;
    Alcotest.test_case "gunichar maps to int (get_uint)" `Quick
      test_gunichar_maps_to_int;
    Alcotest.test_case "gchar* maps to string" `Quick
      test_gchar_star_maps_to_string;
    Alcotest.test_case "utf8 maps to string" `Quick test_utf8_maps_to_string;
    Alcotest.test_case "same-ns enum Orientation -> Ocgtk_enums.orientation"
      `Quick test_same_ns_enum_orientation;
    Alcotest.test_case
      "cross-ns bitfield Gdk.ModifierType -> Ocgdk_enums.modifiertype" `Quick
      test_cross_ns_bitfield_modifiertype;
    Alcotest.test_case "GLib.Variant maps to Gvariant.t" `Quick
      test_glib_variant_maps_to_gvariant;
    Alcotest.test_case "GObject class as gpointer" `Quick
      test_gobject_class_as_pointer;
    Alcotest.test_case "same-ns GObject class -> Widget.t" `Quick
      test_same_ns_gobject_class;
    Alcotest.test_case "same-ns GObject class nullable -> Widget.t option"
      `Quick test_same_ns_gobject_class_nullable;
    Alcotest.test_case "cross-ns GObject class -> Ocgio_raw.File.t" `Quick
      test_cross_ns_gobject_gio_file;
    Alcotest.test_case
      "cross-ns GObject class nullable -> Ocgio_raw.File.t option" `Quick
      test_cross_ns_gobject_gio_file_nullable;
    Alcotest.test_case "GLib.Array is Unsupported" `Quick
      test_garray_is_unsupported;
    Alcotest.test_case "Record with fields is lent" `Quick
      test_record_with_fields_is_lent;
    Alcotest.test_case "Opaque record is copied" `Quick
      test_opaque_record_is_copied;
    Alcotest.test_case "Records that can't be passed" `Quick
      test_unsupported_records;
    Alcotest.test_case "Handler of lent records" `Quick
      test_handler_of_lent_records;
    Alcotest.test_case "callback type is Unsupported" `Quick
      test_callback_type_is_unsupported;
    Alcotest.test_case "void/none return maps to unit" `Quick
      test_void_none_return;
  ]
