open StdLabels
open Types

type element =
  | Scalar of { mapping : type_mapping; range : (string * string) option }
  | Flag
  | Nested of type_mapping

type pointer =
  | String
  | String_array
  | Reference of type_mapping
  | Reference_array of type_mapping
  | Counted_array of { length : string; element : element }

type shape =
  | One of element
  | Fixed_array of { size : int; element : element }
  | Pointer of pointer

type field = {
  gir : gir_record_field;
  name : string;
  ocaml_type : string;
  is_option : bool;
  shape : shape;
}

let find ~ctx ~c_type =
  Type_mappings.find_record_by_c_type ~ctx c_type
  |> Fun.flip Option.bind (fun record ->
      if Record_ownership.is_value_record ~ctx record then Some record else None)

let range ~bits (gir_type : gir_type) (mapping : type_mapping) =
  if not (String.equal mapping.ocaml_type "int") then None
  else
    match bits with
    | Some bits -> Some ("0", Fmt.str "%d" ((1 lsl bits) - 1))
    | None -> (
        match Type_mappings.int_range gir_type.name with
        | Some range -> Some range
        | None ->
            Fmt.failwith "no range known for the integer type %s" gir_type.name)

(* [Type_mappings] leaves [guint8] out because an argument of that type is
   nearly always part of a block of bytes, which is not an array of integers in
   OCaml. A field is a small number. *)
let guint8 =
  {
    ocaml_type = "UInt8.t";
    c_type = "guint8";
    c_to_ml = "Val_uint8";
    ml_to_c = "UInt8_val";
    layer2_class = None;
    is_value_type_record = false;
    transfer_strategy = Ts_none;
  }

let find_mapping ~ctx (gir_type : gir_type) =
  if String.equal gir_type.name guint8.c_type then Some guint8
  else Type_mappings.find_type_mapping_for_gir_type ~ctx gir_type

let element ~ctx ~bits (gir_type : gir_type) =
  match (bits, find_mapping ~ctx gir_type) with
  | Some 1, _ -> (Flag, "bool")
  | _, None -> Fmt.failwith "field type %s is not supported" gir_type.name
  | _, Some mapping when mapping.is_value_type_record ->
      (Nested mapping, mapping.ocaml_type)
  | _, Some mapping ->
      ( Scalar { mapping; range = range ~bits gir_type mapping },
        mapping.ocaml_type )

let reference_mapping ~ctx (gir_type : gir_type) =
  match Type_mappings.find_type_mapping_for_gir_type ~ctx gir_type with
  | Some mapping -> mapping
  | None -> Fmt.failwith "field type %s is not supported" gir_type.name

let pointer ~ctx (gir_type : gir_type) : Record_ownership.pointer -> _ =
  function
  | String -> (String, "string")
  | String_array -> (String_array, "string array")
  | Reference ->
      let mapping = reference_mapping ~ctx gir_type in
      (Reference mapping, mapping.ocaml_type)

let shape ~ctx (gir : gir_record_field) (gir_type : gir_type) =
  match (gir_type.array, Record_ownership.pointer_field ~ctx gir_type) with
  | Some { fixed_size = Some size; element_type; _ }, _ ->
      let element, ocaml_type = element ~ctx ~bits:None element_type in
      (Fixed_array { size; element }, ocaml_type ^ " array")
  | _, Some kind ->
      let pointer, ocaml_type = pointer ~ctx gir_type kind in
      (Pointer pointer, ocaml_type)
  | _, None ->
      let element, ocaml_type = element ~ctx ~bits:gir.field_bits gir_type in
      (One element, ocaml_type)

let make_field (gir : gir_record_field) (shape, ocaml_type) =
  let can_be_option =
    match shape with
    | Pointer (String | Reference _) -> true
    | Pointer (String_array | Reference_array _ | Counted_array _)
    | One _ | Fixed_array _ ->
        false
  in
  if gir.field_non_null && not can_be_option then
    Fmt.failwith "non_null has no effect on field %s: it is never an option"
      gir.field_name;
  {
    gir;
    name = Utils.ocaml_parameter_name gir.field_name;
    ocaml_type;
    is_option = can_be_option && not gir.field_non_null;
    shape;
  }

let field ~ctx (gir : gir_record_field) =
  match gir.field_type with
  | None -> Fmt.failwith "field %s has no type" gir.field_name
  | Some gir_type -> make_field gir (shape ~ctx gir gir_type)

let accessible_field ~ctx ({ gir; content; _ } : Record_fields.t) =
  match content with
  | Same_as_value_record -> field ~ctx gir
  | Reference_array element_type ->
      let mapping = reference_mapping ~ctx element_type in
      make_field gir
        (Pointer (Reference_array mapping), mapping.ocaml_type ^ " array")
  | Counted_array { length; element_type } ->
      let element, ocaml_type = element ~ctx ~bits:None element_type in
      make_field gir
        (Pointer (Counted_array { length; element }), ocaml_type ^ " array")

let fields ~ctx (record : gir_record) = List.map record.fields ~f:(field ~ctx)

let field_type field =
  if field.is_option then field.ocaml_type ^ " option" else field.ocaml_type

let required_version ~ctx field =
  Option.map
    (fun version ->
      ( Option.value field.gir.field_version_namespace
          ~default:ctx.namespace.namespace_name,
        version ))
    field.gir.field_version

let is_flat =
  List.for_all ~f:(fun field -> String.equal field.ocaml_type "float")

type default = { ml : string; c : string }

let parse_default field text =
  match field.ocaml_type with
  | "bool" ->
      bool_of_string_opt text
      |> Option.map (fun b ->
          { ml = string_of_bool b; c = (if b then "Val_true" else "Val_false") })
  | "int" ->
      int_of_string_opt text
      |> Option.map (fun i ->
          { ml = Fmt.str "(%d)" i; c = Fmt.str "Val_long(%d)" i })
  | "float" ->
      float_of_string_opt text
      |> Option.map (fun f -> { ml = Fmt.str "(%h)" f; c = Fmt.str "%h" f })
  | "UInt8.t" ->
      Option.bind (int_of_string_opt text) (fun i ->
          if i < 0 || i > 255 then None
          else
            Some
              {
                ml = Fmt.str "(UInt8.of_int %d)" i;
                c = Fmt.str "Val_uint8(%d)" i;
              })
  | _ -> None

let implicit_default field =
  match field.shape with
  | Pointer (String_array | Reference_array _ | Counted_array _) ->
      Some { ml = "[||]"; c = "Atom(0)" }
  | Pointer (String | Reference _) | One _ | Fixed_array _ -> None

let default field =
  match field.gir.field_default with
  | None -> implicit_default field
  | Some text -> (
      match parse_default field text with
      | Some default -> Some default
      | None ->
          Fmt.failwith "default %s of field %s does not fit its type %s" text
            field.gir.field_name (field_type field))
