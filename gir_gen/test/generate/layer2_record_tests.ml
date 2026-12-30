(* Unit tests for Layer2_record: a record's module in the main library, and
   the module groups that leave records out of layer 2 cycles. *)

open Gir_gen_lib
open Gir_gen_lib.Generate
open Type_factory

let gtk = make_gir_namespace ~namespace_name:"Gtk" ()

let list_of element_type ~name =
  make_gir_type ~name ~array:(make_gir_array ~element_type ()) ()

let widget = make_gir_type ~name:"Widget" ~c_type:"GtkWidget*" ()
let iter = make_gir_type ~name:"TextIter" ~c_type:"GtkTextIter*" ()

let iter_out =
  make_gir_param ~param_name:"end" ~param_type:iter ~direction:Types.Out ()

let widget_out =
  make_gir_param ~param_name:"found" ~param_type:widget ~nullable:true
    ~direction:Types.Out ()

let meth ?(return_type = void_type) ?parameters ?throws method_name =
  make_gir_method ~method_name
    ~c_identifier:("gtk_text_iter_" ^ method_name)
    ~return_type ?parameters ?throws ()

(* One function for each way to mention an object, and [compare] and
   [next_line], which mention none. *)
let object_methods =
  [
    meth "get_widget" ~return_type:widget;
    meth "get_child" ~return_type:{ widget with nullable = true };
    meth "get_children" ~return_type:(list_of widget ~name:"GLib.List");
    meth "load" ~return_type:widget ~throws:true;
    meth "set_child"
      ~parameters:
        [
          make_gir_param ~param_name:"child" ~param_type:widget ~nullable:true
            ();
        ];
    meth "find" ~return_type:gboolean_type ~parameters:[ widget_out ];
  ]

let plain_methods =
  [
    meth "compare" ~return_type:gint_type
      ~parameters:[ make_gir_param ~param_name:"rhs" ~param_type:iter () ];
    meth "next_line" ~return_type:gboolean_type ~parameters:[ iter_out ];
  ]

let constructor =
  make_gir_constructor ~ctor_name:"new" ~c_identifier:"gtk_text_iter_new"
    ~ctor_parameters:
      [
        make_gir_param ~param_name:"widgets"
          ~param_type:
            {
              (list_of widget ~name:"array") with
              c_type = Some "GtkWidget**";
              array =
                Some
                  (make_gir_array ~zero_terminated:true ~element_type:widget ());
            }
          ();
      ]
    ()

let record ?(constructors = []) methods =
  make_gir_record ~record_name:"TextIter" ~c_type:"GtkTextIter"
    ~glib_get_type:"gtk_text_iter_get_type" ~constructors ~methods ()

let widget_class = make_gir_class ~class_name:"Widget" ~c_type:"GtkWidget" ()

let ctx record =
  make_generation_context ~namespace:gtk ~classes:[ widget_class ]
    ~records:[ record ] ()

let interface record =
  Layer2_record.generate_interface ~ctx:(ctx record)
    (Types.entity_of_record record)
  |> Ml_ast_helpers.parse_interface

let implementation record =
  Layer2_record.generate_implementation ~ctx:(ctx record)
    (Types.entity_of_record record)
  |> Ml_ast_helpers.parse_implementation

let object_record =
  record ~constructors:[ constructor ] (object_methods @ plain_methods)

(* ---------- records without objects ------------------------------ *)

let test_plain_record_reexports_layer1 () =
  let record = record plain_methods in
  let structure = implementation record in
  Alcotest.(check (list string))
    "the implementation includes the layer 1 module" [ "Raw.Text_iter" ]
    (Ml_ast_helpers.included_modules structure);
  Alcotest.(check int) "and nothing else" 1 (List.length structure);
  Alcotest.(check (list string))
    "the interface keeps the types equal" [ "Raw.Text_iter" ]
    (Ml_ast_helpers.strengthened_includes (interface record))

(* ---------- records with objects --------------------------------- *)

let test_type_is_shared () =
  let type_decl =
    Ml_ast_helpers.find_type_declaration_sig (interface object_record) "t"
    |> Helpers.assert_some_value "t"
  in
  Alcotest.(check (option string))
    "t is the layer 1 type" (Some "Raw.Text_iter.t")
    (Option.map Ml_ast_helpers.core_type_to_string type_decl.ptype_manifest)

let signature_of signature name =
  let description =
    match Ml_ast_helpers.find_value_declaration_sig signature name with
    | Some description -> description
    | None ->
        Helpers.assert_some_value name
          (Ml_ast_helpers.find_external_sig signature name)
  in
  Fmt.str "%a" Ppxlib.Pprintast.core_type description.pval_type

let test_signatures () =
  let signature = interface object_record in
  List.iter
    (fun (name, expected) ->
      Alcotest.(check string) name expected (signature_of signature name))
    [
      ("new_", "Widget.widget_t array -> t");
      ("get_widget", "t -> Widget.widget_t");
      ("get_child", "t -> Widget.widget_t option");
      ("get_children", "t -> Widget.widget_t list");
      ("load", "t -> (Widget.widget_t, GError.t) result");
      ("set_child", "t -> Widget.widget_t option -> unit");
      ("find", "t -> (bool * Widget.widget_t option)");
      ("compare", "t -> t -> int");
      ("next_line", "t -> (bool * t)");
    ]

let test_only_object_functions_are_wrapped () =
  let is_external name =
    Ml_ast_helpers.find_external_sig (interface object_record) name
    |> Option.is_some
  in
  let is_defined name =
    Ml_ast_helpers.find_let_binding (implementation object_record) name
    |> Option.is_some
  in
  List.iter
    (fun (m : Types.gir_method) ->
      Alcotest.(check (pair bool bool))
        (m.method_name ^ " is defined here")
        (false, true)
        (is_external m.method_name, is_defined m.method_name))
    object_methods;
  List.iter
    (fun (m : Types.gir_method) ->
      Alcotest.(check (pair bool bool))
        (m.method_name ^ " comes from layer 1")
        (true, false)
        (is_external m.method_name, is_defined m.method_name))
    plain_methods

(* The definitions, compared as syntax trees printed the same way *)
let test_definitions () =
  let printed structure name =
    Ml_ast_helpers.find_let_binding structure name
    |> Helpers.assert_some_value name
    |> fun (binding : Ppxlib.Parsetree.value_binding) ->
    Fmt.str "%a" Ppxlib.Pprintast.expression binding.pvb_expr
  in
  let expected =
    Ml_ast_helpers.parse_implementation
      {|
let new_ (widgets : Widget.widget_t array) =
  Raw.Text_iter.new_ (Array.map (fun c -> c#as_widget) widgets)
let get_widget self = new Widget.widget (Raw.Text_iter.get_widget self)
let get_child self =
  Option.map (fun ret -> new Widget.widget ret) (Raw.Text_iter.get_child self)
let get_children self =
  List.map (fun ret -> new Widget.widget ret) (Raw.Text_iter.get_children self)
let load self = Result.map (fun ret -> new Widget.widget ret) (Raw.Text_iter.load self)
let set_child self (child : Widget.widget_t option) =
  Raw.Text_iter.set_child self (Option.map (fun c -> c#as_widget) child)
let find self =
  (fun (r0, r1) -> (r0, Option.map (fun ret -> new Widget.widget ret) r1))
    (Raw.Text_iter.find self)
|}
  in
  let actual = implementation object_record in
  List.iter
    (fun name ->
      Alcotest.(check string) name (printed expected name) (printed actual name))
    [
      "new_";
      "get_widget";
      "get_child";
      "get_children";
      "load";
      "set_child";
      "find";
    ]

(* ---------- module groups ---------------------------------------- *)

let test_records_leave_layer2_cycles () =
  let record = record [ meth "get_widget" ~return_type:widget ] in
  let widget_class =
    make_gir_class ~class_name:"Widget" ~c_type:"GtkWidget"
      ~methods:[ meth "get_iter" ~return_type:iter ]
      ()
  in
  let ctx =
    make_generation_context ~namespace:gtk ~classes:[ widget_class ]
      ~records:[ record ] ()
  in
  let entities =
    [ Types.entity_of_class widget_class; Types.entity_of_record record ]
  in
  let groups = Dependency_analysis.compute_module_groups ctx entities in
  let members groups =
    List.map
      (fun group ->
        Dependency_analysis.entities_of_group group
        |> List.map (fun (e : Types.entity) -> e.name)
        |> List.sort String.compare)
      groups
  in
  Alcotest.(check (list (list string)))
    "layer 1 combines them"
    [ [ "TextIter"; "Widget" ] ]
    (members groups.l1);
  Alcotest.(check (list (list string)))
    "layer 2 leaves the class on its own" [ [ "Widget" ] ] (members groups.l2)

(* ---------- doc names -------------------------------------------- *)

let test_members_are_functions_at_both_layers () =
  let names =
    Emitted_members.names ~ctx:(ctx object_record)
      (Types.entity_of_record object_record)
  in
  let find (layer : Types.doc_member_names) =
    Types.StringMap.find_opt "next_line" layer.dm_methods
  in
  Alcotest.(check (pair (option string) (option string)))
    "a function with an out parameter is in both"
    (Some "next_line", Some "next_line")
    (find names.dm_l1, find names.dm_l2)

let tests =
  [
    ( "a record without objects re-exports layer 1",
      `Quick,
      test_plain_record_reexports_layer1 );
    ("a record with objects shares its type", `Quick, test_type_is_shared);
    ("signatures use layer 2 objects", `Quick, test_signatures);
    ( "only functions with objects are wrapped",
      `Quick,
      test_only_object_functions_are_wrapped );
    ("wrapped functions convert objects", `Quick, test_definitions);
    ("records leave layer 2 cycles", `Quick, test_records_leave_layer2_cycles);
    ( "members have the same names at both layers",
      `Quick,
      test_members_are_functions_at_both_layers );
  ]
