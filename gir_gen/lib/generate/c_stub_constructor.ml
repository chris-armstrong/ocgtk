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
let generate_constructor_return_stmt ~throws ~borrows_from ~val_macro ~var_name
    =
  if throws then
    Fmt.str
      "if (error == NULL) CAMLreturn(Res_Ok(%s(%s))); else \
       CAMLreturn(Res_Error(Val_GError(error)));"
      val_macro var_name
  else
    Fmt.str "CAMLreturn(%s);"
      (C_stub_borrow.hold borrows_from (Fmt.str "%s(%s)" val_macro var_name))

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
    generate_constructor_return_stmt ~throws ~borrows_from:ctor.borrows_from
      ~val_macro ~var_name
  in
  let cleanup_section =
    if List.length cleanup_code > 0 then
      Fmt.str "\n    %s" (String.concat ~sep:"\n    " cleanup_code)
    else ""
  in

  if param_count > 5 then
    let body_code =
      Fmt.str "%s%s\n%s *%s = %s(%s);%s\n%s\n%s" array_decls error_decl c_type
        var_name c_name c_call_args ref_sink_stmt cleanup_section return_stmt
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
      array_decls error_decl c_type var_name c_name c_call_args ref_sink_stmt
      cleanup_section return_stmt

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

  let params, param_names =
    Length_parameter.filtered_constructor_parameters ctor
    |> List.length |> C_stub_helpers.make_constructor_params
  in
  let parameters =
    C_stub_parameters.convert ~ctx ~c_identifier:ctor.c_identifier
      ctor.ctor_parameters
  in

  (* Build constructor call string with error parameter if needed *)
  let c_call_args =
    build_constructor_call
      (C_stub_borrow.arguments ~parameters:ctor.ctor_parameters
         ctor.borrows_from parameters.arguments)
      ctor.throws
  in

  (* Build the complete constructor function with return handling *)
  let real_stub =
    build_constructor_return ~c_type ~class_name ctor (List.length params)
      params param_names c_call_args ref_sink_stmt val_macro var_name
      ~array_decls:
        (parameters.declarations
        ^ C_stub_borrow.declaration ~parameters:ctor.ctor_parameters
            ctor.borrows_from)
      ~cleanup_code:parameters.cleanups
  in

  (* Note: Version guards should only be emitted at the class level in gir_gen.ml
     If we are here, it means the class has no version but this member does.
     Only emit member-level guard in that case. *)
  real_stub
