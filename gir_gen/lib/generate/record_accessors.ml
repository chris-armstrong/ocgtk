open StdLabels
open Types

type accessor = {
  field : Value_record.field;
  getter : string option;
  setter : string option;
}

type t = {
  accessors : accessor list;
  has_update : bool;
  has_copy : bool;
  has_make : bool;
}

let none =
  { accessors = []; has_update = false; has_copy = false; has_make = false }

let taken_names ~ctx record =
  let { dm_methods; dm_constructors; _ } =
    Emitted_members.function_names ~ctx (entity_of_record record)
  in
  let names map = StringMap.bindings map |> List.map ~f:snd in
  names dm_methods @ names dm_constructors

let is_signal_parameter ~ctx (record : gir_record) =
  let passes_record (signal : gir_signal) =
    List.exists signal.sig_parameters ~f:(fun (p : gir_param) ->
        String.equal p.param_type.name record.record_name)
  in
  List.exists ctx.classes ~f:(fun (cls : gir_class) ->
      List.exists cls.signals ~f:passes_record)
  || List.exists ctx.interfaces ~f:(fun (intf : gir_interface) ->
      List.exists intf.signals ~f:passes_record)

let is_lent ~ctx record =
  match Record_fields.passing ~ctx record with
  | Some `Lent -> is_signal_parameter ~ctx record
  | Some `Copied | None -> false

let of_record ~ctx (record : gir_record) =
  let taken = taken_names ~ctx record in
  let is_free name = not (List.mem name ~set:taken) in
  let free_name name = if is_free name then Some name else None in
  let accessor (field : Record_fields.t) =
    let value_field = Value_record.accessible_field ~ctx field in
    let property = Utils.ocaml_property_name field.gir.field_name in
    {
      field = value_field;
      getter = free_name value_field.name;
      setter = (if field.settable then free_name ("set_" ^ property) else None);
    }
  in
  let accessors =
    List.map (Record_fields.accessible ~ctx record) ~f:accessor
    |> List.filter ~f:(fun { getter; setter; _ } ->
        Option.is_some getter || Option.is_some setter)
  in
  let settable =
    List.filter accessors ~f:(fun { setter; _ } -> Option.is_some setter)
  in
  let is_mutable = not (List.is_empty settable) in
  {
    accessors;
    has_update = is_mutable && is_free "update";
    has_copy = (is_mutable || is_lent ~ctx record) && is_free "copy";
    has_make =
      is_mutable && is_free "make"
      && List.compare_lengths settable record.fields = 0;
  }

let find ~ctx ~c_type =
  Type_mappings.find_record_by_c_type ~ctx c_type
  |> Option.fold ~none ~some:(of_record ~ctx)
