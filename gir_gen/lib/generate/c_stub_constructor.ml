(* C Stub Code Generation - Constructor Support *)

open Containers
open StdLabels
open Types

module Log =
  (val Logs.src_log
         (Logs.Src.create "gir_gen.c_stub_constructor"
            ~doc:"C stub code generation for constructor support"))

(* [generate_constructor_error_decl ~throws] generates error declaration if constructor throws.
   Returns "GError *error = NULL;\n    " if throws=true, otherwise returns empty string. *)
let generate_constructor_error_decl ~throws =
  if throws then "GError *error = NULL;\n    " else ""

(* [generate_constructor_return_stmt ~throws ~val_macro ~var_name] generates return statement
   based on throws flag. If throws=true, generates conditional return handling error.
   Otherwise generates simple CAMLreturn with converted value. *)
let generate_constructor_return_stmt ~throws ~val_macro ~var_name =
  if throws then
    Fmt.str
      "if (error == NULL) CAMLreturn(Res_Ok(%s(%s))); else \
       CAMLreturn(Res_Error(Val_GError(error)));"
      val_macro var_name
  else Fmt.str "CAMLreturn(%s(%s));" val_macro var_name

type argument = {
  expression : string;  (** What the stub passes to C *)
  declaration : string option;  (** C code that has to run before the call *)
  cleanup : string option;  (** C code that has to run after the call *)
}

let plain_argument expression =
  { expression; declaration = None; cleanup = None }

let list_argument ~ctx ~arg_name (param_type : gir_type) =
  match
    ( C_stub_list_conv.list_kind_of_type param_type,
      C_stub_list_conv.generate_param_list_conversion ~ctx ~ocaml_var:arg_name
        ~gir_type:param_type )
  with
  | Some list_kind, Some (c_var, conversion) ->
      {
        expression = c_var;
        declaration = Some conversion;
        cleanup =
          Some
            (C_stub_list_conv.cleanup_for_in_param ~list_kind
               ~element_unref_fn:"g_object_unref"
               ~transfer:param_type.transfer_ownership c_var);
      }
  | None, _ | _, None -> plain_argument arg_name

let array_argument ~ctx ~arg_name ~nullable (param_type : gir_type)
    (array_info : gir_array) =
  let element_type = array_info.element_type in
  match Type_mappings.find_type_mapping_for_gir_type ~ctx element_type with
  | None ->
      Fmt.failwith "Array element type '%s' not supported in constructor"
        element_type.name
  | Some element_mapping ->
      let element_c_type =
        Option.value element_type.c_type ~default:element_mapping.c_type
      in
      let conversion, c_var, _length_var, cleanup =
        C_stub_helpers.generate_array_ml_to_c ~ctx ~var:arg_name ~array_info
          ~element_mapping ~element_c_type
          ~transfer_ownership:param_type.transfer_ownership ~nullable
      in
      {
        expression = c_var;
        declaration = Some conversion;
        cleanup = (if String.is_empty cleanup then None else Some cleanup);
      }

let single_argument ~ctx ~arg_name ~nullable (param_type : gir_type) =
  Type_mappings.find_type_mapping_for_gir_type ~ctx param_type
  |> Option.map (fun mapping ->
      C_stub_helpers.nullable_ml_to_c_expr ~var:arg_name
        ~gir_type:{ param_type with nullable }
        ~mapping ())
  |> Option.value ~default:arg_name
  |> plain_argument

(* Converts a parameter that OCaml passes to the stub as [arg_name]. *)
let ocaml_argument ~ctx ~arg_name ({ param_type; _ } as p : gir_param) =
  let nullable = p.nullable || param_type.nullable in
  if Gir_type_pred.is_list param_type then
    list_argument ~ctx ~arg_name param_type
  else
    match param_type.array with
    | Some array_info ->
        array_argument ~ctx ~arg_name ~nullable param_type array_info
    | None -> single_argument ~ctx ~arg_name ~nullable param_type

(* One argument for each C parameter. OCaml doesn't pass the lengths, so they
   don't count towards the number in the stub's argument names. *)
let constructor_arguments ~ctx ~lengths parameters =
  List.mapi parameters ~f:(fun param_index p ->
      (C_stub_lengths.expression lengths ~param_index, p))
  |> List.fold_left_map ~init:1 ~f:(fun arg_number (length, p) ->
      match length with
      | Some length -> (arg_number, plain_argument length)
      | None ->
          let arg_name = Fmt.str "arg%d" arg_number in
          (arg_number + 1, ocaml_argument ~ctx ~arg_name p))
  |> snd

(* [generate_constructor_c_call_args ~ctx ~c_identifier ~ctor_parameters] builds the
   C call arguments. Returns tuple of (argument_expressions, cleanup_code_list,
   declarations_buffer). *)
let generate_constructor_c_call_args ~ctx ~c_identifier ~ctor_parameters =
  let lengths = C_stub_lengths.of_parameters ctor_parameters in
  let arguments = constructor_arguments ~ctx ~lengths ctor_parameters in
  let declarations =
    C_stub_lengths.checks ~c_identifier lengths
    @ List.filter_map arguments ~f:(fun argument -> argument.declaration)
  in
  let decls = Buffer.create 1024 in
  List.iter declarations ~f:(fun code ->
      Buffer.add_string decls (Fmt.str "    %s\n" code));
  ( List.map arguments ~f:(fun argument -> argument.expression),
    List.filter_map arguments ~f:(fun argument -> argument.cleanup),
    decls )

(* [build_constructor_params parameters] builds C parameter declarations and names.
   Returns tuple of (param_count, params_list, param_names_list).
   Handles the zero-parameter case with a unit parameter. *)
let build_constructor_params parameters =
  match List.length parameters with
  | 0 -> (1, [ "value unit" ], [ "unit" ])
  | n ->
      let params =
        List.mapi ~f:(fun i _ -> Fmt.str "value arg%d" (i + 1)) parameters
      in
      let param_names =
        List.mapi ~f:(fun i _ -> Fmt.str "arg%d" (i + 1)) parameters
      in
      (n, params, param_names)

(* [build_constructor_call c_args throws] constructs the C function call argument string.
   Combines converted C arguments with optional error parameter for throwing constructors.
   Returns the complete argument list as a comma-separated string. *)
let build_constructor_call c_args throws =
  let base_args = String.concat ~sep:", " c_args in
  if throws then String.concat ~sep:", " [ base_args; "&error" ] else base_args

(* [build_constructor_return ~c_type ~class_name ctor param_count params param_names c_call_args ref_sink_stmt val_macro var_name]
    generates the complete C constructor function including error handling and return logic.
    Handles both the >5 parameter case (using C_stub_helpers.generate_multi_param_function) and the normal case.
    Returns the complete C function code as a string. *)
let build_constructor_return ~c_type ~class_name (ctor : gir_constructor)
    param_count params param_names c_call_args ref_sink_stmt val_macro var_name
    ~array_decls ~cleanup_code =
  let c_name = ctor.c_identifier in
  let throws = ctor.throws in
  let error_decl = generate_constructor_error_decl ~throws in
  let return_stmt =
    generate_constructor_return_stmt ~throws ~val_macro ~var_name
  in
  let array_decls_str = Buffer.contents array_decls in
  let cleanup_section =
    if List.length cleanup_code > 0 then
      Fmt.str "\n    %s" (String.concat ~sep:"\n    " cleanup_code)
    else ""
  in

  if param_count > 5 then
    let body_code =
      Fmt.str "%s%s\n%s *%s = %s(%s);%s\n%s\n%s" array_decls_str error_decl
        c_type var_name c_name c_call_args ref_sink_stmt cleanup_section
        return_stmt
    in
    C_stub_helpers.generate_multi_param_function
      ~ml_name:(Utils.ml_constructor_name ~class_name ~constructor:ctor)
      ~params ~param_names body_code
  else
    Fmt.str
      "\n\
       CAMLexport CAMLprim value %s(%s)\n\
       {\n\
       CAMLparam%d(%s);\n\
       %s%s\n\
       %s *%s = %s(%s);%s\n\
       %s\n\
       %s\n\
       }"
      (Utils.ml_constructor_name ~class_name ~constructor:ctor)
      (String.concat ~sep:", " params)
      param_count
      (String.concat ~sep:", " param_names)
      array_decls_str error_decl c_type var_name c_name c_call_args
      ref_sink_stmt cleanup_section return_stmt

(* [generate_c_constructor ~ctx ~c_type ~class_name ctor] generates a C wrapper function
   for a GIR constructor. Handles parameter conversion from OCaml to C types, C constructor
   invocation, ref_sink for GObject types (to handle Floating transfer semantics), and
   conversion of result to OCaml. Supports error handling if constructor throws. Generates
   both native and bytecode (multi-arg) variants when parameter count exceeds 5. Wraps with
   version guards if the class or constructor has a version. Returns the complete C function
   code as a string. *)
let generate_c_constructor ~ctx ~c_type ~class_name (ctor : gir_constructor) =
  let is_record =
    Option.is_some (Type_mappings.find_record_by_c_type ~ctx c_type)
  in
  let val_macro =
    if is_record then Record_ownership.adopt_to_ml c_type else "Val_" ^ c_type
  in
  let var_name = "obj" in

  (* Check if this is a GObject constructor - for GObjects, always ref_sink *)
  let ref_sink_stmt =
    (* Try to look up the type mapping for the constructor's return type *)
    let dummy_gir_type =
      {
        name = c_type;
        c_type = Some (c_type ^ "*");
        nullable = false;
        transfer_ownership = Types.TransferNone;
        array = None;
      }
    in
    match Type_mappings.find_type_mapping_for_gir_type ~ctx dummy_gir_type with
    | Some { transfer_strategy = Types.Ts_gobject; _ } ->
        (* GObject constructors always need ref_sink regardless of transfer annotation *)
        Fmt.str "\nif (%s) g_object_ref_sink(%s);" var_name var_name
    | _ -> ""
  in

  (* Build C parameter declarations and names *)
  let param_count, params, param_names =
    build_constructor_params
      (Length_parameter.filtered_constructor_parameters ctor)
  in

  (* Build C call arguments - handle nullable parameters and arrays *)
  let c_args, cleanup_code, array_decls =
    generate_constructor_c_call_args ~ctx ~c_identifier:ctor.c_identifier
      ~ctor_parameters:ctor.ctor_parameters
  in

  (* Build constructor call string with error parameter if needed *)
  let c_call_args = build_constructor_call c_args ctor.throws in

  (* Build the complete constructor function with return handling *)
  let real_stub =
    build_constructor_return ~c_type ~class_name ctor param_count params
      param_names c_call_args ref_sink_stmt val_macro var_name ~array_decls
      ~cleanup_code
  in

  (* Note: Version guards should only be emitted at the class level in gir_gen.ml
     If we are here, it means the class has no version but this member does.
     Only emit member-level guard in that case. *)
  real_stub
