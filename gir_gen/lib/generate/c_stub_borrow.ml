open Containers
open StdLabels
open Types

let pointer = "ml_owner_ptr(owner)"
let is_source ~name (p : gir_param) = String.equal p.param_name name

let source_value ~parameters = function
  | Self -> "self"
  | Parameter name -> (
      let lengths = C_stub_lengths.of_parameters parameters in
      let argument =
        Option.bind
          (CCList.find_idx (is_source ~name) parameters)
          (fun (param_index, _) -> C_stub_lengths.source lengths ~param_index)
      in
      match argument with
      | Some (Argument stub_name) -> stub_name
      | Some (Length _) | None ->
          Fmt.failwith "%s: no value to borrow from" name)

let declaration ~parameters borrow =
  Option.map_or ~default:""
    (fun { source; copied } ->
      Fmt.str "ocgtk_owner *owner = %s(%s);\n"
        (if copied then "ml_owner_of_copy" else "ml_owner_of_value")
        (source_value ~parameters source))
    borrow

let instance_argument borrow argument =
  match borrow with
  | Some { source = Self; _ } -> pointer
  | Some { source = Parameter _; _ } | None -> argument

let arguments ~parameters borrow arguments =
  match borrow with
  | Some { source = Parameter name; _ } ->
      List.map2 parameters arguments ~f:(fun p argument ->
          if is_source ~name p then pointer else argument)
  | Some { source = Self; _ } | None -> arguments

let hold borrow result =
  if Option.is_some borrow then Fmt.str "ml_hold_owner(%s, owner)" result
  else result

let kept_object c_type = c_type ^ "_kept_object"

let keeping (record : gir_record) result =
  if Option.is_some record.keeps_alive then
    Fmt.str "ml_keep_object(%s, %s(ptr))" result (kept_object record.c_type)
  else result

let kept_object_function (record : gir_record) =
  let c_type = record.c_type in
  let getter =
    Option.bind record.keeps_alive (fun name ->
        List.find_opt record.methods ~f:(fun (meth : gir_method) ->
            String.equal meth.method_name name))
  in
  Option.map_or ~default:""
    (fun (getter : gir_method) ->
      Fmt.str
        "/* If every byte is zero, C never filled in the record, and it has no \
         object. */\n\
         static gpointer %s(gconstpointer record) {\n\
        \  const %s *ptr = record;\n\
        \  static const %s unset = {0};\n\
        \  if (memcmp(ptr, &unset, sizeof unset) == 0) return NULL;\n\
        \  return %s(ptr);\n\
         }\n\n"
        (kept_object c_type) c_type c_type getter.c_identifier)
    getter

let share ~c_type ~record ~source =
  Fmt.str "ml_share_kept_object(%s, %s, %s);\n" record source
    (kept_object c_type)

let copy_body (record : gir_record) =
  let c_type = record.c_type in
  if Option.is_none record.keeps_alive then
    Fmt.str "  CAMLreturn(%s(%s_val(self)));\n"
      (Record_ownership.copy_to_ml c_type)
      c_type
  else
    Fmt.str
      "  CAMLlocal1(result);\n\
      \  result = ml_gir_record_val_ptr_with_type(ml_gir_record_gtype_val(self),\n\
      \      %s(self));\n\
      \  %s  CAMLreturn(result);\n"
      (Record_ownership.copy_from_ml c_type)
      (share ~c_type ~record:"result" ~source:"self")

let share_kept ~ctx ~c_type (meth : gir_method) =
  let keeps_object =
    Type_mappings.find_record_by_c_type ~ctx c_type
    |> Option.exists (fun (record : gir_record) ->
        Option.is_some record.keeps_alive)
  in
  match meth.parameters with
  | [ { param_type = { c_type = Some source; _ }; _ } ]
    when keeps_object
         && Utils.is_void_return_type meth.return_type
         && (not meth.instance_is_const)
         && String.equal source (Fmt.str "const %s*" c_type) ->
      share ~c_type ~record:"self" ~source:"arg1"
  | [] | _ :: _ -> ""

let check_required ~c_type (meth : gir_method) =
  Option.map_or ~default:""
    (fun field ->
      Fmt.str
        "if (%s_val(self)->%s == NULL)\n\
        \  caml_invalid_argument(\"%s: the %s of the %s is NULL\");\n"
        c_type field meth.c_identifier field c_type)
    meth.requires
