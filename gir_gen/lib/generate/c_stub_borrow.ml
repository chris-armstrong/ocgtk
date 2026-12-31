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

let check_required ~c_type (meth : gir_method) =
  Option.map_or ~default:""
    (fun field ->
      Fmt.str
        "if (%s_val(self)->%s == NULL)\n\
        \  caml_invalid_argument(\"%s: the %s of the %s is NULL\");\n"
        c_type field meth.c_identifier field c_type)
    meth.requires
