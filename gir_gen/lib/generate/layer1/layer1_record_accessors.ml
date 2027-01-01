open StdLabels
open Gen_buffer
open Types

let field_type ~class_name (field : Value_record.field) =
  Type_mappings.simplify_self_reference ~class_name
    ~ocaml_type:(Value_record.field_type field)

let getter_note ~ctx (field : Value_record.field) =
  match field.shape with
  | Pointer (String_array | Reference_array _ | Counted_array _) ->
      Some "The array is empty when C has [NULL]."
  | Pointer (String | Reference _) | One _ | Fixed_array _ ->
      Layer1_value_record.missing_field_note ~ctx field

let getter_doc ~ctx (field : Value_record.field) =
  Doc_emit.item_doc ~indent:""
    ~refs:(Doc_resolve.env_of_ctx ctx)
    ~context:Doc_translate.Member
    ~fallback:(Fmt.str "The field [%s]." field.gir.field_name)
    ?suffix:(getter_note ~ctx field) field.gir.field_doc

let getter ~ctx ~class_name ~buf field name =
  Layer1_helpers.documented_external ~doc:(getter_doc ~ctx field)
    ~ocaml_name:name
    ~signature:(Fmt.str "t -> %s" (field_type ~class_name field))
    ~ml_name:(C_stub_record_accessors.getter_stub_name ~ctx ~class_name field)
    ~param_count:1
  |> Buffer.add_string buf

let setter_note (field : Value_record.field) =
  match field.shape with
  | Pointer (Counted_array _) ->
      "\n\n\
       @raise Invalid_argument if the array's length differs from the current \
       one, or if a number in it is out of range. The elements before that one \
       are set."
  | Pointer (String | String_array | Reference _ | Reference_array _)
  | One _ | Fixed_array _ ->
      ""

let setter ~ctx ~class_name ~buf field name =
  bprintf buf "external %s : t -> %s -> unit = %S\n" name
    (field_type ~class_name field)
    (C_stub_record_accessors.setter_stub_name ~ctx ~class_name field);
  bprintf buf "(** Sets [%s], in this copy of the record only.%s *)\n\n"
    field.gir.field_name (setter_note field)

let settable (accessors : Record_accessors.accessor list) =
  List.filter_map accessors ~f:(fun { Record_accessors.field; setter; _ } ->
      Option.map (fun setter -> (field, setter)) setter)

let update ~output_mode ~class_name ~buf fields =
  let argument ((field : Value_record.field), _) =
    Fmt.str "?%s:%s -> " field.name (field_type ~class_name field)
  in
  let parameter ((field : Value_record.field), _) = Fmt.str "?%s " field.name in
  let set ((field : Value_record.field), setter) =
    Fmt.str "  (match %s with None -> () | Some value -> %s self value)"
      field.name setter
  in
  match output_mode with
  | Layer1_helpers.Interface ->
      bprintf buf
        "val update : %st -> unit\n(** Sets the fields that are given. *)\n\n"
        (List.map fields ~f:argument |> String.concat ~sep:"")
  | Layer1_helpers.Implementation ->
      bprintf buf "let update %sself =\n%s\n\n"
        (List.map fields ~f:parameter |> String.concat ~sep:"")
        (List.map fields ~f:set |> String.concat ~sep:";\n")

let make ~ctx ~output_mode ~class_name ~buf fields =
  let value_fields = List.map fields ~f:fst in
  match output_mode with
  | Layer1_helpers.Interface ->
      Layer1_value_record.make_signature value_fields buf
  | Layer1_helpers.Implementation ->
      let set (field, setter) =
        Fmt.str "  %s self %s;\n" setter field.Value_record.name
      in
      bprintf buf "external zero : unit -> t = %S\n\n"
        (C_stub_record_accessors.zero_stub_name ~ctx ~class_name);
      bprintf buf "let make %s=\n  let self = zero () in\n%s  self\n\n"
        (Layer1_value_record.make_parameters value_fields)
        (List.map fields ~f:set |> String.concat ~sep:"")

let setters ~ctx ~output_mode ~class_name ~buf
    ({ accessors; has_update; has_copy; has_make } : Record_accessors.t) =
  let fields = settable accessors in
  List.iter fields ~f:(fun (field, name) ->
      setter ~ctx ~class_name ~buf field name);
  if has_update then update ~output_mode ~class_name ~buf fields;
  if has_copy then
    bprintf buf
      "external copy : t -> t = %S\n\
       (** A new record with the same contents. Changing it doesn't change the \
       original. *)\n\n"
      (C_stub_record_accessors.copy_stub_name ~ctx ~class_name);
  if has_make then make ~ctx ~output_mode ~class_name ~buf fields

let generate ~ctx ~output_mode ~class_name ~buf (t : Record_accessors.t) =
  if not (List.is_empty t.accessors) then bprintf buf "(* Fields *)\n\n";
  List.iter t.accessors ~f:(fun { Record_accessors.field; getter = name; _ } ->
      Option.iter (getter ~ctx ~class_name ~buf field) name);
  setters ~ctx ~output_mode ~class_name ~buf t
