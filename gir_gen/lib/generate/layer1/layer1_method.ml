(* Layer 1 Method - Method generation for OCaml interfaces *)

open StdLabels
open Types

(** Build the OCaml method signature type string *)
let build_method_signature ~ctx ~class_name (meth : gir_method) =
  let parameters = Length_parameter.filtered_method_parameters meth in
  let param_types =
    List.filter_map
      ~f:(Layer1_helpers.convert_method_param_to_ocaml_type ~ctx ~class_name)
      parameters
  in

  let ret_type_ocaml =
    if Utils.is_void_return_type meth.return_type then "unit"
    else
      Layer1_helpers.map_gir_type_to_ocaml ~ctx ~class_name
        ~gir_type:meth.return_type ~is_nullable:meth.return_type.nullable
  in

  let out_types =
    List.filter_map
      ~f:(Layer1_helpers.convert_out_param_to_ocaml_type ~ctx ~class_name)
      parameters
  in

  let final_ret_type =
    Layer1_helpers.method_result_type meth ~return_type:ret_type_ocaml
      ~out_types
  in
  String.concat ~sep:" -> "
    (Layer1_helpers.method_param_types meth param_types @ [ final_ret_type ])

(** Generate a single method declaration and write it to the buffer. The caller
    selects the methods ({!Emitted_members.l1_methods}). *)
let generate_method_decl ~ctx ~class_name ~c_type ~c_symbol_prefix ~buf
    (meth : gir_method) =
  let ml_name = Utils.ml_method_name ~class_name meth in
  let ocaml_name =
    Utils.ocaml_function_name ~class_name ~c_type ?c_symbol_prefix
      meth.method_name
  in
  let param_count = List.length (Method_instance.c_param_names meth) in
  let doc = Entity_doc.method_ ~refs:(Doc_resolve.env_of_ctx ctx) meth in
  Layer1_helpers.documented_external ~doc ~ocaml_name
    ~signature:(build_method_signature ~ctx ~class_name meth)
    ~ml_name ~param_count
  |> Buffer.add_string buf
