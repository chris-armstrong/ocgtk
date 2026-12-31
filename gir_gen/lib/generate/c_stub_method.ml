(* C Stub Code Generation - Method Support *)

open Containers
open StdLabels
open Types

(* Out parameter conversion module - handles conversion from C to OCaml for out/inout parameters *)
module Out_conv = C_stub_method_out

(* Option binding operator for flattening nested Option.bind chains *)
let ( let* ) = Option.bind

module Log =
  (val Logs.src_log
         (Logs.Src.create "gir_gen.c_stub_method"
            ~doc:"C stub code generation for method support"))

(* [generate_ref_sink_stmt ~transfer_ownership mapping] generates a ref_sink statement
   for GObject types. Records need none: their converter copies or adopts. Returns a newline + g_object_ref_sink call for TransferNone/Floating
   transfer modes (to ensure proper reference counting). Returns empty string for
   TransferFull/TransferContainer (already owned) or if not a GObject type. *)
let generate_ref_sink_stmt ~transfer_ownership (mapping : Types.type_mapping) =
  match mapping.transfer_strategy with
  | Types.Ts_gobject -> (
      match transfer_ownership with
      | Types.TransferNone | Types.TransferFloating ->
          "\nif (result) g_object_ref_sink(result);"
      | Types.TransferFull | Types.TransferContainer -> "")
  | Types.Ts_gvariant -> (
      match transfer_ownership with
      | Types.TransferNone -> "\nif (result) g_variant_ref(result);"
      | Types.TransferFull | Types.TransferContainer | Types.TransferFloating ->
          "")
  | Types.Ts_none | Types.Ts_value _ | Types.Ts_value_pointers
  | Types.Ts_boxed _ | Types.Ts_plain_data | Types.Ts_plain_pointers
  | Types.Ts_c_owned ->
      ""

(* [handle_void_return ~c_name ~args ~out_array_conv_code ~out_array_cleanup_list]
   generates the C call, return statement, and cleanup list for void return functions.
   If out_array_conv_code is non-empty, inserts it after the C call. Returns a tuple of
   (c_call_code, return_statement, cleanup_list). *)
let handle_void_return ~c_name ~args ~out_array_conv_code ~out_conversions
    ~out_array_cleanup_list =
  let c_call_with_conv =
    if String.length out_array_conv_code > 0 then
      Fmt.str "%s(%s);\n%s" c_name args out_array_conv_code
    else Fmt.str "%s(%s);" c_name args
  in
  ( c_call_with_conv,
    C_stub_helpers.build_return_statement ~throws:false None out_conversions,
    out_array_cleanup_list )

(* [handle_optional_return] is for a function that fills in a record and returns
   FALSE when it could not: [None], or [Some] of what it filled in. *)
let handle_optional_return ~c_name ~args ~out_array_conv_code ~out_conversions
    ~out_array_cleanup_list =
  ( Fmt.str "gboolean result = %s(%s);\n%s" c_name args out_array_conv_code,
    String.concat ~sep:"\n    "
      ("CAMLlocal1(ret);" :: "if (!result) CAMLreturn(Val_none);"
       :: C_stub_helpers.store_results out_conversions
      @ [ "CAMLreturn(Val_some(ret));" ]),
    out_array_cleanup_list )

(* [handle_array_return ~ctx ~meth ~c_name ~args ~out_array_conv_code ~ret_type
                        ~out_conversions ~out_array_cleanup_list] handles array return types.
   Generates C call with result variable, extracts element C type from array info, converts
   C array to OCaml using generate_array_c_to_ml, and builds return statement with out-parameter
   conversions. Collects all cleanup code (both out-array and return-array cleanup).
   Returns tuple of (c_call_code, return_conversion_statement, cleanup_list). *)
let handle_array_return ~ctx ~(meth : gir_method) ~c_name ~args
    ~out_array_conv_code ~ret_type ~out_conversions ~out_array_cleanup_list =
  let array_info =
    meth.return_type.array
    |> Out_conv.option_get_exn
         ~message:
           "handle_array_return: meth.return_type.array is None - this is a \
            bug in GIR metadata"
  in
  let element_c_type =
    Out_conv.get_element_c_type ~fallback:ret_type array_info
  in
  (* Check if array length comes from an out parameter *)
  let length_expr =
    match array_info.length with
    | Some length_idx -> (
        (* Find the parameter at length_idx *)
        match List.nth_opt meth.parameters length_idx with
        | Some { direction = Out; _ } | Some { direction = InOut; _ } ->
            Some (Out_conv.var_name_for_direction Out length_idx)
        | _ -> None)
    | None -> None
  in
  let conv_code, ml_array_var, array_cleanup =
    C_stub_helpers.generate_array_c_to_ml ~ctx ~var:"result" ~array_info
      ~length_expr ~element_c_type
      ~transfer_ownership:meth.return_type.transfer_ownership
      ~nullable:meth.return_type.nullable ()
  in
  let c_call_base = Fmt.str "%s result = %s(%s);" ret_type c_name args in
  let c_call =
    if String.length out_array_conv_code > 0 then
      Fmt.str "%s\n%s    %s" c_call_base out_array_conv_code conv_code
    else Fmt.str "%s\n    %s" c_call_base conv_code
  in
  let ret_conv =
    C_stub_helpers.build_return_statement ~throws:meth.throws
      (Some ml_array_var) out_conversions
  in
  let additional_cleanups =
    out_array_cleanup_list
    @ if String.length array_cleanup > 0 then [ array_cleanup ] else []
  in
  (c_call, ret_conv, additional_cleanups)

(* [handle_scalar_return ~ctx ~meth ~c_name ~args ~out_array_conv_code ~ret_type
                       ~mapping ~out_conversions ~out_array_cleanup_list] handles scalar return types.
   Generates C call with result variable, converts result from C to OCaml via nullable_c_to_ml_expr,
   adds ref_sink statement if return type is a GObject (to handle Floating transfer semantics),
   and builds return statement with out-parameter conversions. Appends out-array conversion code
   after C call if present. Returns tuple of (c_call_code, return_conversion_statement, cleanup_list). *)
let handle_scalar_return ~ctx ~(meth : gir_method) ~c_name ~args
    ~out_array_conv_code ~ret_type ~mapping ~out_conversions
    ~out_array_cleanup_list =
  let ml_result =
    C_stub_helpers.nullable_c_to_ml_expr ~ctx ~var:"result"
      ~gir_type:meth.return_type ~mapping ()
  in
  let ref_sink_stmt =
    generate_ref_sink_stmt
      ~transfer_ownership:meth.return_type.transfer_ownership mapping
  in
  let c_call_base =
    Fmt.str "%s result = %s(%s);%s" ret_type c_name args ref_sink_stmt
  in
  let c_call =
    if String.length out_array_conv_code > 0 then
      Fmt.str "%s\n%s" c_call_base out_array_conv_code
    else c_call_base
  in
  ( c_call,
    C_stub_helpers.build_return_statement ~throws:meth.throws
      (Some (C_stub_borrow.hold meth.borrows_from ml_result))
      out_conversions,
    out_array_cleanup_list )

(* [handle_list_return ~ctx ~meth ~c_name ~args ~ret_type ~out_array_conv_code
                        ~out_conversions ~out_array_cleanup_list] handles GList/GSList return types.
    Uses the macro-based conversion from C_stub_list_conv. *)
let handle_list_return ~ctx ~(meth : gir_method) ~c_name ~args
    ~out_array_conv_code ~out_conversions:_ ~out_array_cleanup_list =
  match
    C_stub_list_conv.generate_return_list_conversion ~ctx ~c_var:"c_result"
      ~gir_type:meth.return_type
  with
  | None ->
      failwith
        "handle_list_return: generate_return_list_conversion returned None - \
         this is a bug"
  | Some (decls, conv_code) ->
      (* Always use GList* for the variable; cast away const when the GIR
         c:type says const GList*.  Val_GList_with uses g_list_last and the
         cleanup uses g_list_free, neither of which accept const GList*. *)
      let c_call_base =
        if Gir_type_pred.is_pointer_to_const meth.return_type then
          Fmt.str "GList* c_result = (GList*)%s(%s);" c_name args
        else Fmt.str "GList* c_result = %s(%s);" c_name args
      in
      let c_call =
        if String.length out_array_conv_code > 0 then
          Fmt.str "%s\n    %s\n    %s" decls c_call_base out_array_conv_code
        else Fmt.str "%s\n    %s" decls c_call_base
      in
      let ret_conv =
        if meth.throws then
          Fmt.str
            "if (error == NULL) {\n\
            \        %s\n\
            \        CAMLreturn(Res_Ok(result));\n\
            \    } else CAMLreturn(Res_Error(Val_GError(error)));"
            conv_code
        else
          Fmt.str "%s\n    CAMLreturn(%s);" conv_code
            (C_stub_borrow.hold meth.borrows_from "result")
      in
      (c_call, ret_conv, out_array_cleanup_list)

(* [handle_non_void_return ~ctx ~meth ~c_name ~args ~ret_type ~out_array_conv_code
                           ~out_conversions ~out_array_cleanup_list] handles non-void return types.
    Dispatches to array, list, or scalar handlers based on return type.
    Raises failwith if no type mapping found for the return type. *)
let handle_non_void_return ~ctx ~(meth : gir_method) ~c_name ~args ~ret_type
    ~out_array_conv_code ~out_conversions ~out_array_cleanup_list =
  (* Check for GList/GSList types first - they need special handling *)
  if Gir_type_pred.is_list meth.return_type then
    handle_list_return ~ctx ~meth ~c_name ~args ~out_array_conv_code
      ~out_conversions ~out_array_cleanup_list
  else
    match
      Type_mappings.find_type_mapping_for_gir_type ~ctx meth.return_type
    with
    | Some mapping ->
        if Option.is_some meth.return_type.array then
          handle_array_return ~ctx ~meth ~c_name ~args ~out_array_conv_code
            ~ret_type ~out_conversions ~out_array_cleanup_list
        else
          handle_scalar_return ~ctx ~meth ~c_name ~args ~out_array_conv_code
            ~ret_type ~mapping ~out_conversions ~out_array_cleanup_list
    | None ->
        (* No type mapping found - fail with clear error *)
        Fmt.failwith
          "No type mapping found for return type: name='%s' c_type='%s' in \
           method %s. This indicates missing type information in the context \
           or GIR metadata."
          meth.return_type.name
          (Option.value meth.return_type.c_type ~default:"<none>")
          meth.c_identifier

(* [build_return_conversion ~ctx ~meth ~c_name ~args ~ret_type ~out_array_conv_code
                             ~out_conversions ~out_array_cleanup_list] builds the complete return
   conversion for a method. Dispatches to void, array, or scalar handlers based on return type.
   If no type mapping found for non-void return, raises failwith with diagnostic error message.
   Returns tuple of (c_call_code, return_conversion_statement, cleanup_list). *)
let build_return_conversion ~ctx ~(meth : gir_method) ~c_name ~args ~ret_type
    ~out_array_conv_code ~out_conversions ~out_array_cleanup_list =
  match ret_type with
  | _ when Method_instance.is_optional meth ->
      handle_optional_return ~c_name ~args ~out_array_conv_code ~out_conversions
        ~out_array_cleanup_list
  | _ when Method_instance.is_filled meth ->
      handle_void_return ~c_name ~args ~out_array_conv_code ~out_conversions
        ~out_array_cleanup_list
  | Some "void" | None ->
      handle_void_return ~c_name ~args ~out_array_conv_code ~out_conversions
        ~out_array_cleanup_list
  | Some ret_type ->
      handle_non_void_return ~ctx ~meth ~c_name ~args ~ret_type
        ~out_array_conv_code ~out_conversions ~out_array_cleanup_list

(* [build_method_call ~meth ~c_name ~c_args] builds the C function call code.
   Returns the complete C call string with any necessary conversion code. *)
let build_method_call ~(meth : gir_method) ~c_name ~c_args =
  let args =
    String.concat ~sep:", " c_args ^ if meth.throws then ", &error" else ""
  in
  Fmt.str "%s(%s);" c_name args

(* [build_method_return ~ctx ~meth ~c_name ~c_args ~instance_results] handles return
   value conversion from C to OCaml. [instance_results] converts the record the
   function changed or filled in, if it did. Generates conversion code for out-parameters and return values.
   Returns a tuple of (c_call_code, return_conversion_statement, cleanup_list). *)
let build_method_return ~ctx ~(meth : gir_method) ~c_name ~c_args
    ~instance_results =
  let ret_type = meth.return_type.c_type in
  let out_array_length_map =
    Out_conv.build_out_array_length_map meth.parameters
  in
  let out_array_conversions_buf = Buffer.create 256 in

  (* Collect out parameter conversions using rev_map for results and concat for cleanups *)
  let params_with_idx = List.mapi ~f:(fun i p -> (p, i)) meth.parameters in
  let results_rev, cleanups_rev =
    List.fold_left
      ~f:(fun (results_rev, cleanups_rev) (p, idx) ->
        let result, new_cleanups =
          Out_conv.process_out_param_conversion ~ctx ~out_array_length_map
            ~out_array_conversions_buf ~parameters:meth.parameters (p, idx)
        in
        let is_length =
          Length_parameter.is_length ~return_type:meth.return_type
            meth.parameters ~param_index:idx
        in
        match Option.filter (fun _ -> not is_length) result with
        | Some r -> (r :: results_rev, List.rev_append new_cleanups cleanups_rev)
        | None -> (results_rev, List.rev_append new_cleanups cleanups_rev))
      ~init:([], []) params_with_idx
  in
  let out_conversions = instance_results @ List.rev results_rev in
  let out_array_cleanup_list = List.rev cleanups_rev in
  let out_array_conv_code = Buffer.contents out_array_conversions_buf in

  let c_call_code, ret_conv, return_cleanups =
    let args_str =
      String.concat ~sep:", " c_args ^ if meth.throws then ", &error" else ""
    in
    build_return_conversion ~ctx ~meth ~c_name ~args:args_str ~ret_type
      ~out_array_conv_code ~out_conversions ~out_array_cleanup_list
  in
  (c_call_code, ret_conv, return_cleanups)

(* [instance_converter ~ctx ~c_type meth] is the converter for [self]. A record
   method that consumes its instance gets a copy, since OCaml still frees the
   original. *)
let instance_converter ~ctx ~c_type (meth : gir_method) =
  let is_copyable_record =
    Type_mappings.find_record_by_c_type ~ctx c_type
    |> Option.exists (fun r ->
        Record_ownership.(can_copy (strategy_of_record ~ctx r)))
  in
  match meth.instance_transfer with
  | TransferFull when is_copyable_record -> Record_ownership.copy_from_ml c_type
  | TransferFull | TransferNone | TransferContainer | TransferFloating ->
      c_type ^ "_val"

type instance_code = {
  declaration : string;
  argument : string;
  results : string list;
}

(* The instance argument. A record the function changes or fills in is a struct
   on the stub's stack, which is a result as well. *)
let instance_code ~ctx ~c_type (meth : gir_method) =
  let results = [ Record_ownership.copy_to_ml c_type ^ "(instance)" ] in
  match meth.instance_role with
  | Instance_in ->
      {
        declaration = "";
        argument = Fmt.str "%s(self)" (instance_converter ~ctx ~c_type meth);
        results = [];
      }
  | Instance_updated ->
      {
        declaration = Fmt.str "%s *instance = %s_val(self);\n" c_type c_type;
        argument = "instance";
        results;
      }
  | Instance_filled ->
      {
        declaration = Fmt.str "%s *instance = &(%s){0};\n" c_type c_type;
        argument = "instance";
        results;
      }

(* [generate_c_method ~ctx ~c_type meth class_name] generates a C wrapper function for a GIR method.
    Takes self parameter (instance) and processes in/out/inout parameter conversions to/from OCaml.
    Handles C method invocation with proper argument passing, return value conversion (void/array/scalar),
    and post-call cleanup code. Uses length parameter maps for array parameter handling. Supports
    error handling if method throws GError. Generates both native and bytecode (multi-arg) variants
    when parameter count exceeds 5. Wraps with version guards if the class or method has a version.
    Returns the complete C function code as a string. *)
let generate_c_method ~ctx ~c_type (meth : gir_method) class_name =
  let c_name = meth.c_identifier in
  let ml_name = Utils.ml_method_name ~class_name meth in
  let params, param_names = C_stub_helpers.make_method_params meth in
  let param_count = List.length params in

  let instance = instance_code ~ctx ~c_type meth in

  (* Build C call - handle nullable parameters *)
  let parameters =
    C_stub_parameters.convert ~ctx ~c_identifier:meth.c_identifier
      meth.parameters
  in
  let c_args =
    C_stub_borrow.instance_argument meth.borrows_from instance.argument
    :: C_stub_borrow.arguments ~parameters:meth.parameters meth.borrows_from
         parameters.arguments
  in

  (* Build return conversion *)
  let locals = Buffer.create 256 in
  if meth.throws then Buffer.add_string locals "GError *error = NULL;\n";
  Buffer.add_string locals instance.declaration;
  Buffer.add_string locals parameters.declarations;
  Buffer.add_string locals (C_stub_borrow.check_required ~c_type meth);
  Buffer.add_string locals
    (C_stub_borrow.declaration ~parameters:meth.parameters meth.borrows_from);
  let locals = Buffer.contents locals in
  let c_call, ret_conv, return_cleanups =
    build_method_return ~ctx ~meth ~c_name ~c_args
      ~instance_results:instance.results
  in

  (* Emit cleanup code for arrays (both parameter and return cleanups) *)
  let all_cleanups = parameters.cleanups @ return_cleanups in
  let cleanup_section =
    if List.length all_cleanups > 0 then
      "\n    " ^ String.concat ~sep:"\n    " all_cleanups
    else ""
  in

  (* Generate the real method stub *)
  let real_stub =
    if param_count > 5 then
      let body_code =
        Fmt.str "%s\n%s%s\n%s" locals c_call cleanup_section ret_conv
      in
      C_stub_helpers.generate_multi_param_function ~ml_name ~params ~param_names
        body_code
    else
      Fmt.str
        "\n\
         CAMLexport CAMLprim value %s(%s)\n\
         {\n\
         CAMLparam%d(%s);\n\
         %s\n\
         %s%s\n\
         %s\n\
         }\n"
        ml_name
        (String.concat ~sep:", " params)
        param_count
        (String.concat ~sep:", " param_names)
        locals c_call cleanup_section ret_conv
  in

  (* Note: Version guards should only be emitted at the class level in gir_gen.ml
     If we are here, it means the class has no version but this member does.
     Only emit member-level guard in that case. *)
  real_stub
