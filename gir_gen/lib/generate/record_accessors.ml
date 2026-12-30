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

(* The names of the methods and constructors the module already has *)
let taken_names ~ctx (record : gir_record) =
  let methods =
    Emitted_members.l1_methods ~ctx ~entity_kind:Filtering.Record record.methods
    |> List.map ~f:(fun (meth : gir_method) ->
        Utils.ocaml_function_name ~class_name:record.record_name
          meth.method_name)
  in
  let constructors =
    Emitted_members.constructors ~ctx record.constructors
    |> List.map ~f:(Utils.ocaml_constructor_name ~class_name:record.record_name)
  in
  methods @ constructors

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
    has_copy = is_mutable && is_free "copy";
    has_make =
      is_mutable && is_free "make"
      && List.compare_lengths settable record.fields = 0;
  }

let find ~ctx ~c_type =
  Type_mappings.find_record_by_c_type ~ctx c_type
  |> Option.fold ~none ~some:(of_record ~ctx)
