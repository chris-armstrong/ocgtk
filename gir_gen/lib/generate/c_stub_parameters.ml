open Containers
open StdLabels
open Types

type t = {
  declarations : string;
  arguments : string list;
  cleanups : string list;
}

type argument = {
  expression : string;
  declaration : string;
  cleanup : string option;
}

let plain expression = { expression; declaration = ""; cleanup = None }

let out_argument ~param_index ~base_type ~(mapping : type_mapping option)
    (p : gir_param) =
  let var_name = C_stub_method_out.var_name_for_direction Out param_index in
  let variable initial_value =
    {
      expression = "&" ^ var_name;
      declaration = Fmt.str "%s %s%s;\n" base_type var_name initial_value;
      cleanup = None;
    }
  in
  match p.param_type.array with
  | Some { fixed_size = Some size; _ } when p.caller_allocates ->
      {
        expression = var_name;
        declaration = Fmt.str "%s %s[%d];\n" base_type var_name size;
        cleanup = None;
      }
  | Some _ -> variable " = NULL"
  | None ->
      (* A record is zeroed because it is copied after the call even if the
         function left it unset. *)
      let is_record =
        Option.exists (fun (m : type_mapping) -> m.is_value_type_record) mapping
      in
      variable (if is_record then " = {0}" else "")

(* The mapping says so for a record of another namespace, and the analysis for
   one of the current namespace. *)
let is_struct ~ctx ~(mapping : type_mapping option) (p : gir_param) =
  Option.exists (fun (m : type_mapping) -> m.is_value_type_record) mapping
  || (C_stub_helpers.analyze_property_type ~ctx p.param_type).record_info
     |> Option.exists (fun ((record : gir_record), _, _) -> not record.opaque)

let scalar ?consumed ~arg_name ~mapping p =
  Option.map
    (fun mapping ->
      C_stub_helpers.nullable_ml_to_c_expr ?consumed ~var:arg_name
        ~gir_type:(Gir_type_pred.type_of_param p)
        ~mapping ())
    mapping
  |> Option.value ~default:arg_name

let inout_argument ~ctx ~param_index ~arg_name ~base_type ~mapping p =
  let var_name = C_stub_method_out.var_name_for_direction InOut param_index in
  if is_struct ~ctx ~mapping p then
    {
      expression = var_name;
      declaration =
        Fmt.str "%s %s_val = *%s;\n%s *%s = &%s_val;\n" base_type var_name
          (scalar ~consumed:false ~arg_name ~mapping p)
          base_type var_name var_name;
      cleanup = None;
    }
  else
    {
      expression = "&" ^ var_name;
      declaration =
        Fmt.str "%s %s = %s;\n" base_type var_name (scalar ~arg_name ~mapping p);
      cleanup = None;
    }

let list_argument ~ctx ~arg_name ({ param_type; _ } : gir_param) =
  match
    ( C_stub_list_conv.list_kind_of_type param_type,
      C_stub_list_conv.generate_param_list_conversion ~ctx ~ocaml_var:arg_name
        ~gir_type:param_type )
  with
  | Some list_kind, Some (c_var, conversion) ->
      {
        expression = c_var;
        declaration = Fmt.str "    %s\n" conversion;
        cleanup =
          Some
            (C_stub_list_conv.cleanup_for_in_param ~list_kind
               ~element_unref_fn:"g_free"
               ~transfer:param_type.transfer_ownership c_var);
      }
  | None, _ | _, None -> plain arg_name

let array_argument ~ctx ~arg_name ~base_type ~mapping (p : gir_param)
    (array_info : gir_array) =
  match mapping with
  | None ->
      Fmt.failwith "%s: array element type '%s' not supported" p.param_name
        array_info.element_type.name
  | Some element_mapping ->
      let conversion, c_var, _length_var, cleanup =
        C_stub_helpers.generate_array_ml_to_c ~ctx ~var:arg_name ~array_info
          ~element_mapping
          ~element_c_type:
            (C_stub_method_out.get_element_c_type ~fallback:base_type array_info)
          ~transfer_ownership:p.param_type.transfer_ownership
          ~nullable:(Gir_type_pred.is_nullable_param p)
      in
      {
        expression = c_var;
        declaration = Fmt.str "    %s\n" conversion;
        cleanup = Option.if_ (fun code -> not (String.is_empty code)) cleanup;
      }

(* A value record that points to other memory. The struct is filled in for the
   call and cleared after it. *)
let struct_argument ~arg_name ~c_type (p : gir_param) =
  (match p.param_type.transfer_ownership with
  | TransferNone -> ()
  | TransferFull | TransferContainer | TransferFloating ->
      Fmt.failwith "%s takes over a %s, which holds pointers" p.param_name
        c_type);
  let fill value =
    Fmt.str "%s(%s, &c_%s)"
      (Record_ownership.fill_from_ml c_type)
      value arg_name
  in
  {
    expression =
      (if Gir_type_pred.is_nullable_param p then
         Fmt.str "Is_some(%s) ? %s : NULL" arg_name
           (fill (Fmt.str "Some_val(%s)" arg_name))
       else fill arg_name);
    declaration = Fmt.str "    %s c_%s = {0};\n" c_type arg_name;
    cleanup =
      Some (Fmt.str "%s(&c_%s);" (Record_ownership.clear c_type) arg_name);
  }

let in_argument ~ctx ~arg_name ~base_type ~mapping (p : gir_param) =
  if Gir_type_pred.is_list p.param_type then list_argument ~ctx ~arg_name p
  else
    match (p.param_type.array, mapping) with
    | Some array_info, _ ->
        array_argument ~ctx ~arg_name ~base_type ~mapping p array_info
    | None, Some mapping when Record_ownership.needs_clearing mapping ->
        struct_argument ~arg_name ~c_type:mapping.c_type p
    | None, _ -> plain (scalar ~arg_name ~mapping p)

let argument ~ctx ~lengths param_index (p : gir_param) =
  let mapping =
    Type_mappings.find_type_mapping_for_gir_type ~ctx p.param_type
  in
  let base_type =
    C_stub_helpers.get_c_type_str ~ctx p.param_type
    |> C_stub_helpers.base_c_type_of
  in
  match (p.direction, C_stub_lengths.source lengths ~param_index) with
  | Out, _ -> out_argument ~param_index ~base_type ~mapping p
  | In, Some (Length expression) -> plain expression
  | In, Some (Argument arg_name) ->
      in_argument ~ctx ~arg_name ~base_type ~mapping p
  | InOut, Some (Argument arg_name) ->
      inout_argument ~ctx ~param_index ~arg_name ~base_type ~mapping p
  | InOut, Some (Length _) | (In | InOut), None ->
      Fmt.failwith "%s: no value for the parameter" p.param_name

let convert ~ctx ~c_identifier parameters =
  let lengths = C_stub_lengths.of_parameters parameters in
  let checks =
    C_stub_lengths.checks ~c_identifier lengths
    |> List.map ~f:(Fmt.str "    %s\n")
  in
  let arguments = List.mapi parameters ~f:(argument ~ctx ~lengths) in
  {
    declarations =
      String.concat ~sep:""
        (checks @ List.map arguments ~f:(fun { declaration; _ } -> declaration));
    arguments = List.map arguments ~f:(fun { expression; _ } -> expression);
    cleanups = List.filter_map arguments ~f:(fun { cleanup; _ } -> cleanup);
  }
