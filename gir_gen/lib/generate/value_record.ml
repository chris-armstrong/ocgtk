open StdLabels
open Types

type element =
  | Scalar of { mapping : type_mapping; range : (string * string) option }
  | Flag
  | Nested of type_mapping

type shape = One of element | Fixed_array of { size : int; element : element }

type field = {
  gir : gir_record_field;
  name : string;
  ocaml_type : string;
  shape : shape;
}

let find ~ctx ~c_type =
  List.find_opt ctx.records ~f:(fun (record : gir_record) ->
      String.equal record.c_type c_type
      && Record_ownership.is_value_record ~ctx record)

(* Every GIR type whose OCaml type is a plain [int] *)
let int_ranges =
  [
    ("gchar", ("G_MININT8", "G_MAXINT8"));
    ("gint", ("G_MININT", "G_MAXINT"));
    ("guint", ("0", "G_MAXUINT"));
    ("glong", ("G_MINLONG", "G_MAXLONG"));
    ("gulong", ("0", "ML_MAX_GULONG"));
    ("gssize", ("G_MINSSIZE", "G_MAXSSIZE"));
    ("gunichar", ("0", "G_MAXUINT32"));
    ("Glyph", ("0", "G_MAXUINT32"));
    ("GlyphUnit", ("G_MININT32", "G_MAXINT32"));
  ]

let range ~bits (gir_type : gir_type) (mapping : type_mapping) =
  if not (String.equal mapping.ocaml_type "int") then None
  else
    match bits with
    | Some bits -> Some ("0", Fmt.str "%d" ((1 lsl bits) - 1))
    | None -> (
        match List.assoc_opt gir_type.name int_ranges with
        | Some range -> Some range
        | None ->
            Fmt.failwith "no range known for the integer type %s" gir_type.name)

let element ~ctx ~bits (gir_type : gir_type) =
  match (bits, Type_mappings.find_type_mapping_for_gir_type ~ctx gir_type) with
  | Some 1, _ -> (Flag, "bool")
  | _, None -> Fmt.failwith "field type %s is not supported" gir_type.name
  | _, Some mapping when mapping.is_value_type_record ->
      (Nested mapping, mapping.ocaml_type)
  | _, Some mapping ->
      ( Scalar { mapping; range = range ~bits gir_type mapping },
        mapping.ocaml_type )

let field ~ctx (gir : gir_record_field) =
  let shape, ocaml_type =
    match gir.field_type with
    | None -> Fmt.failwith "field %s has no type" gir.field_name
    | Some { array = Some { fixed_size = Some size; element_type; _ }; _ } ->
        let element, ocaml_type = element ~ctx ~bits:None element_type in
        (Fixed_array { size; element }, ocaml_type ^ " array")
    | Some gir_type ->
        let element, ocaml_type = element ~ctx ~bits:gir.field_bits gir_type in
        (One element, ocaml_type)
  in
  { gir; name = Utils.ocaml_parameter_name gir.field_name; ocaml_type; shape }

let fields ~ctx (record : gir_record) = List.map record.fields ~f:(field ~ctx)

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
  | _ -> None

let default field =
  Option.map
    (fun text ->
      match parse_default field text with
      | Some default -> default
      | None ->
          Fmt.failwith "default %s of field %s does not fit its type %s" text
            field.gir.field_name field.ocaml_type)
    field.gir.field_default
