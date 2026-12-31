(* Method generation code for class generation *)

(*E110-removed*)

open StdLabels
open Gen_buffer
open Types

(* Use Class_gen_helpers for shared functions
   Note: open StdLabels is needed here despite Class_gen_helpers having it,
   because opens don't propagate through include *)
include Class_gen_helpers

(* Helper: Build base type with optional handling *)
let build_base_type ~is_nullable class_type =
  if is_nullable then Some (class_type ^ " option") else Some class_type

(* Helper: Build parameter type for hierarchy class parameter *)
let build_param_type_with_hierarchy ~ctx ~same_cluster_classes:_
    ~current_layer2_module p =
  let is_nullable = p.nullable || p.param_type.nullable in
  let gir_type = { p.param_type with nullable = is_nullable } in
  let type_opt =
    Class_gen_type_resolution.resolve_ocaml_type ~ctx ~current_layer2_module
      ~gir_type
  in
  require_type ~location:"map_param_sig.regular" ~gir_type_name:gir_type.name
    type_opt

(* Map parameter to type signature string *)
let map_param_sig ~ctx ~same_cluster_classes ~current_layer2_module p =
  build_param_type_with_hierarchy ~ctx ~same_cluster_classes
    ~current_layer2_module p

(* Helper: Build class type string for hierarchy parameters *)
let build_class_type ~ctx ~current_layer2_module ~same_cluster_classes:_ p _idx
    =
  let class_name_opt =
    Class_gen_type_resolution.resolve_ocaml_type ~ctx ~current_layer2_module
      ~gir_type:p.param_type
  in
  require_type ~location:"build_class_type.hierarchy"
    ~gir_type_name:p.param_type.name class_name_opt

(* Helper: Build parameter type string for a single parameter *)
let build_param_type ~ctx ~same_cluster_classes ~current_layer2_module
    (types, idx) (_, p) =
  match Type_mappings.find_type_mapping_for_gir_type ~ctx p.param_type with
  | Some { layer2_class = Some _; _ } ->
      let class_type =
        build_class_type ~ctx ~current_layer2_module ~same_cluster_classes p idx
      in
      let is_nullable = p.nullable || p.param_type.nullable in
      let base_type = build_base_type ~is_nullable class_type in
      (types @ [ base_type ], idx)
  | _ ->
      let gir_type =
        { p.param_type with nullable = p.nullable || p.param_type.nullable }
      in
      let type_mapping =
        Class_gen_type_resolution.resolve_ocaml_type ~ctx ~current_layer2_module
          ~gir_type
      in
      (types @ [ type_mapping ], idx)

(* Helper: Convert a single parameter's class type in the type string *)
let convert_param_in_string ~ctx:_ ~current_layer2_module:_
    ~same_cluster_classes:_ idx acc (_p : Types.gir_param) =
  (* No longer needed - class types are used directly without # prefix *)
  (idx, acc)

(* Helper: Convert parameter type in string with hierarchy check *)
let convert_param_type_in_string ~ctx ~current_layer2_module
    ~same_cluster_classes (idx, acc) (_, p) =
  match Type_mappings.find_type_mapping_for_gir_type ~ctx p.param_type with
  | Some { layer2_class = Some _; _ } ->
      convert_param_in_string ~ctx ~current_layer2_module ~same_cluster_classes
        idx acc p
  | _ -> (idx, acc)

(* A method of the class, selected by [Emitted_members.l2]. *)
let generate_method_wrappers ~ctx ~module_name ~class_name ~c_type
    ~current_layer2_module ~same_cluster_classes
    ({ meth; name = ocaml_name; conflict } : Emitted_members.l2_method) =
  let ocaml_function_name =
    Utils.ocaml_function_name ~class_name ~c_type meth.method_name
  in
  if conflict then
    (* Comment out conflicting methods in implementation too *)
    Fmt.str
      "  (* method %s = ... *) (* CONFLICT: incompatible signature with parent \
       method *)\n"
      ocaml_name
  else
    (* Check for hierarchy parameters *)
    let param_info =
      List.map (Length_parameter.filtered_method_parameters meth) ~f:(fun p ->
          (Utils.ocaml_parameter_name p.param_name, p))
    in

    (* Track polymorphic parameter index for unique type variables using fold accumulator *)
    let param_types, poly_param_counter =
      List.fold_left param_info ~init:([], 0)
        ~f:(build_param_type ~ctx ~same_cluster_classes ~current_layer2_module)
    in
    let return_type =
      if Utils.is_void_return_type meth.return_type then Some "unit"
      else
        Class_gen_type_resolution.resolve_ocaml_type ~ctx ~current_layer2_module
          ~gir_type:meth.return_type
    in
    let return_object =
      Class_gen_type_resolution.class_object_value ~ctx ~current_layer2_module
        ~nullable:meth.return_type.nullable meth.return_type
    in

    (* Convert #Module.class_type to partial object type for .ml files *)
    let convert_to_partial_object_type type_str =
      (* Convert #GExpression.expression to (#GExpression.expression as 'p1) for explicit polymorphism *)
      (* For same-cluster classes, structural types are already in correct format *)
      (* We keep the # syntax but add 'as 'pN' to make the type variable explicit *)
      let _, result =
        List.fold_left param_info ~init:(0, type_str)
          ~f:
            (convert_param_type_in_string ~ctx ~current_layer2_module
               ~same_cluster_classes)
      in
      result
    in

    let type_annotation =
      let param_types_clean = List.filter_map param_types ~f:Fun.id in
      let ret =
        match return_type with
        | Some t -> t
        | None ->
            Fmt.failwith "Unable to resolve return type for method %s"
              meth.method_name
      in
      let final_ret =
        Layer1.Layer1_helpers.result_type ~throws:meth.throws ret
      in
      let param_types_clean =
        if param_types_clean = [] then [ "unit" ] else param_types_clean
      in
      (* Check for # class type abbreviations BEFORE conversion *)
      let has_type_var =
        List.exists (param_types_clean @ [ final_ret ]) ~f:has_type_variable
      in
      let has_object_type = false in
      let signature =
        String.concat ~sep:" -> " (param_types_clean @ [ final_ret ])
      in
      (* Convert # syntax to partial object types for .ml files *)
      let signature = convert_to_partial_object_type signature in
      (* Add explicit polymorphism if we have type variables OR # object types OR structural types *)
      if has_type_var || has_object_type then
        (* Generate type variable list: 'p1 'p2 'p3 ... *)
        let num_poly_params = poly_param_counter in
        let type_vars =
          if num_poly_params > 0 then
            let vars =
              List.init ~len:num_poly_params ~f:(fun i ->
                  Fmt.str "'p%d" (i + 1))
            in
            String.concat ~sep:" " vars ^ ". "
          else "'a. "
        in
        Fmt.str "%s%s" type_vars signature
      else signature
    in

    let buf = Buffer.create 256 in

    (* Helper to generate method header with optional type annotation *)
    let generate_method_header param_list =
      bprintf buf "  method %s : %s =\n    fun %s ->\n" ocaml_name
        type_annotation param_list
    in

    (* if has_hierarchy_params then begin *)
    (* Generate method with hierarchy parameter coercion *)
    let param_names = List.map param_info ~f:(fun (name, _) -> name) in
    let param_list =
      if param_names = [] then "()" else String.concat ~sep:" " param_names
    in

    generate_method_header param_list;

    List.iter param_info ~f:(fun (name, p) ->
        Class_gen_type_resolution.class_object_value ~ctx ~current_layer2_module
          ~nullable:(p.nullable || p.param_type.nullable)
          p.param_type
        |> Option.iter (fun value ->
            bprintf buf "      let %s = %s in\n" name
              (Class_gen_type_resolution.to_layer1 value name)));
    let call =
      String.concat ~sep:" "
        ((module_name ^ "." ^ ocaml_function_name) :: "obj" :: param_names)
    in
    bprintf buf "      %s\n"
      (Option.fold return_object ~none:call ~some:(fun value ->
           Class_gen_type_resolution.to_layer2 ~throws:meth.throws value call));
    Buffer.contents buf

(* Generate method signature content from parameters and return type *)
let generate_signature_content ~ctx ~same_cluster_classes ~current_layer2_module
    (meth : Types.gir_method) =
  let param_types =
    List.map
      ~f:(fun p ->
        map_param_sig ~ctx ~same_cluster_classes ~current_layer2_module p)
      (Length_parameter.filtered_method_parameters meth)
  in
  let return_type =
    let result =
      if Utils.is_void_return_type meth.return_type then Some "unit"
      else
        Class_gen_type_resolution.resolve_ocaml_type ~ctx ~current_layer2_module
          ~gir_type:meth.return_type
    in
    match result with
    | Some t -> t
    | None ->
        Fmt.failwith "Unable to resolve return type for method %s"
          meth.method_name
  in
  let final_return_type =
    Layer1.Layer1_helpers.result_type ~throws:meth.throws return_type
  in
  let param_types = if param_types = [] then [ "unit" ] else param_types in
  let has_type_var =
    List.exists (param_types @ [ final_return_type ]) ~f:has_type_variable
  in
  let signature =
    String.concat ~sep:" -> " (param_types @ [ final_return_type ])
  in
  (has_type_var, signature)

(* A method of the class type, selected by [Emitted_members.l2]. *)
let generate_method_signatures ~ctx ~current_layer2_module ~same_cluster_classes
    ({ meth; name = ocaml_name; conflict } : Emitted_members.l2_method) =
  if conflict then
    Fmt.str
      "    (* method %s : ... *) (* CONFLICT: incompatible signature with \
       parent method *)\n"
      ocaml_name
  else
    let has_type_var, signature =
      generate_signature_content ~ctx ~same_cluster_classes
        ~current_layer2_module meth
    in
    let doc =
      Entity_doc.method_
        ~refs:(Doc_resolve.class_member (Doc_resolve.env_of_ctx ctx))
        meth
    in
    let quantifier = if has_type_var then "'a. " else "" in
    Doc_emit.around doc
      (Fmt.str "    method %s : %s%s\n" ocaml_name quantifier signature)
