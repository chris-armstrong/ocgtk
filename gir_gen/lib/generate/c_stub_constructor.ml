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

(* The converters of GObjects and value records raise for NULL themselves. *)
let converts_null_to_none ~ctx c_type =
  Type_mappings.find_record_by_c_type ~ctx c_type
  |> Option.exists (fun record ->
      not
        (Record_ownership.is_value
           (Record_ownership.strategy_of_record ~ctx record)))

(* [generate_constructor_return_stmt ~throws ~check_null ~val_macro ~var_name] generates return statement
   based on throws flag. If throws=true, generates conditional return handling error.
   Otherwise generates simple CAMLreturn with converted value. *)
let generate_constructor_return_stmt ~throws ~borrows_from ~check_null
    ~val_macro ~var_name =
  let converted = Fmt.str "%s(%s)" val_macro var_name in
  if throws then
    Fmt.str
      "if (error == NULL) CAMLreturn(Res_Ok(%s)); else \
       CAMLreturn(Res_Error(GError_adopt_to_ml(error)));"
      (check_null converted)
  else
    (* The check goes last, so that the owner is freed before it raises. *)
    Fmt.str "CAMLreturn(%s);"
      (check_null (C_stub_borrow.hold borrows_from converted))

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
    ~array_decls ~cleanup_code ~check_null =
  let c_name = ctor.c_identifier in
  let throws = ctor.throws in
  let error_decl = generate_constructor_error_decl ~throws in
  let return_stmt =
    generate_constructor_return_stmt ~throws ~borrows_from:ctor.borrows_from
      ~check_null ~val_macro ~var_name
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
   invocation, and conversion of result to OCaml. Adds a reference to a new object if
   the constructor doesn't give the caller one. Supports error handling if constructor throws. Generates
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
  let check_null result =
    if converts_null_to_none ~ctx c_type then
      Fmt.str "ml_check_constructed(%s, %S)" result ctor.c_identifier
    else result
  in
  let var_name = "obj" in

  let ref_sink_stmt =
    let result_type =
      {
        name = c_type;
        c_type = Some (c_type ^ "*");
        nullable = false;
        transfer_ownership = ctor.ctor_transfer;
        array = None;
      }
    in
    Type_mappings.find_type_mapping_for_gir_type ~ctx result_type
    |> Option.map_or ~default:""
         (Value_ownership.ref_statement ~var:var_name
            ~transfer:ctor.ctor_transfer)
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
      ~cleanup_code:parameters.cleanups ~check_null
  in

  (* Note: Version guards should only be emitted at the class level in gir_gen.ml
     If we are here, it means the class has no version but this member does.
     Only emit member-level guard in that case. *)
  real_stub
