open StdLabels
open Types

type content =
  | Same_as_value_record
  | Reference_array of gir_type
  | Counted_array of { length : string; element_type : gir_type }

type t = { gir : gir_record_field; content : content; settable : bool }

let is_boxed_pointer ~ctx (record : gir_record) =
  match Record_ownership.strategy_of_record ~ctx record with
  | Ts_boxed _ -> true
  | Ts_value _ | Ts_value_pointers | Ts_plain_data | Ts_plain_pointers
  | Ts_c_owned | Ts_none | Ts_string | Ts_gobject | Ts_gvariant | Ts_gbytes
  | Ts_gerror ->
      false

let is_ref_counted (record : gir_record) =
  let has_method name =
    List.exists record.methods ~f:(fun (meth : gir_method) ->
        String.equal meth.method_name name)
  in
  has_method "ref" && has_method "unref"

let has_copy_method (record : gir_record) =
  List.exists record.methods ~f:(fun (meth : gir_method) ->
      String.equal meth.method_name "copy")

let passing ~ctx (record : gir_record) =
  if not (is_boxed_pointer ~ctx record && has_copy_method record) then None
  else if record.opaque then Some `Copied
  else Some `Lent

let is_mutable ~ctx (record : gir_record) =
  record.owns_pointers
  && is_boxed_pointer ~ctx record
  && not (is_ref_counted record)

let is_nested_value_record ~ctx (gir_type : gir_type) =
  Option.is_none gir_type.array
  && (not (Gir_type_pred.is_pointer gir_type))
  && Type_mappings.is_value_record_type ~ctx gir_type

(* The override's [(length ...)] goes on a field that the GIR describes as a
   pointer to one element. *)
let array_element (gir_type : gir_type) =
  match gir_type.array with
  | Some { element_type; _ } -> element_type
  | None ->
      let without_star c_type =
        String.split_on_char ~sep:'*' c_type |> String.concat ~sep:""
      in
      { gir_type with c_type = Option.map without_star gir_type.c_type }

let pointer_content ~ctx (field : gir_record_field) (gir_type : gir_type) =
  match (field.field_length, gir_type.array) with
  | Some length, _ ->
      let element_type = array_element gir_type in
      if
        Record_ownership.is_plain_type ~ctx element_type
        || is_nested_value_record ~ctx element_type
      then Some (Counted_array { length; element_type })
      else None
  | None, Some { fixed_size = None; array_name = None; element_type; _ }
    when Record_ownership.is_reference ~ctx element_type ->
      Some (Reference_array element_type)
  | None, _ ->
      if
        Option.is_some (Record_ownership.pointer_field ~ctx gir_type)
        || is_nested_value_record ~ctx gir_type
      then Some Same_as_value_record
      else None

let accessible ~ctx (record : gir_record) =
  let is_shared = is_ref_counted record in
  let content (field : gir_record_field) =
    let is_count = is_shared && String.equal field.field_name "ref_count" in
    match field.field_type with
    | Some gir_type when not (field.is_private || is_count) ->
        if Record_ownership.is_plain_type ~ctx gir_type then
          Some Same_as_value_record
        else if record.owns_pointers then pointer_content ~ctx field gir_type
        else None
    | Some _ | None -> None
  in
  let is_mutable = is_mutable ~ctx record in
  let fields =
    if not (is_boxed_pointer ~ctx record) then []
    else
      List.filter_map record.fields ~f:(fun field ->
          content field
          |> Option.map (fun content ->
              {
                gir = field;
                content;
                settable = is_mutable && not field.field_readonly;
              }))
  in
  let is_length field =
    List.exists fields ~f:(fun { content; _ } ->
        match content with
        | Counted_array { length; _ } ->
            String.equal length field.gir.field_name
        | Same_as_value_record | Reference_array _ -> false)
  in
  List.filter fields ~f:(fun field -> not (is_length field))

let converted ~ctx (record : gir_record) =
  if Record_ownership.is_value_record ~ctx record then record.fields
  else List.map (accessible ~ctx record) ~f:(fun { gir; _ } -> gir)
