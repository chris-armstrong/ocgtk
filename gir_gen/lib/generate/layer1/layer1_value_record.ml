open StdLabels
open Gen_buffer
open Types

let missing_field_note ~ctx (field : Value_record.field) =
  match (field.gir.field_version, Value_record.default field) with
  | Some version, Some { ml; _ } ->
      let namespace =
        Option.value field.gir.field_version_namespace
          ~default:ctx.namespace.namespace_name
      in
      Some
        (Fmt.str
           "Needs %s %s. With an older library it reads as [%s], and a value \
            you set is ignored."
           (C_stub_helpers.namespace_display_name namespace)
           version ml)
  | Some _, None | None, _ -> None

let field_declaration ~ctx (field : Value_record.field) =
  let doc =
    Doc_emit.item_doc ~indent:"  "
      ~refs:(Doc_resolve.env_of_ctx ctx)
      ~context:Doc_translate.Member
      ?suffix:(missing_field_note ~ctx field)
      field.gir.field_doc
  in
  Fmt.str "  %s : %s;%s\n" field.name
    (Value_record.field_type field)
    (Doc_emit.member_suffix doc)

let type_declaration ~ctx ~output_mode ?manifest fields buf =
  let manifest =
    Option.fold manifest ~none:"" ~some:(fun path -> path ^ " = ")
  in
  let declaration (field : Value_record.field) =
    match output_mode with
    | Layer1_helpers.Interface -> field_declaration ~ctx field
    | Layer1_helpers.Implementation ->
        Fmt.str "  %s : %s;\n" field.name (Value_record.field_type field)
  in
  bprintf buf "type t = %s{\n%s}\n\n" manifest
    (List.map fields ~f:declaration |> String.concat ~sep:"")

let is_optional (field : Value_record.field) =
  field.is_option || Option.is_some (Value_record.default field)

(* The trailing [unit] lets a caller leave the optional arguments out. *)
let make_signature fields buf =
  let argument (field : Value_record.field) =
    Fmt.str "%s%s:%s -> "
      (if is_optional field then "?" else "")
      field.name field.ocaml_type
  in
  bprintf buf "val make : %s%st\n(** A record with these fields. *)\n\n"
    (List.map fields ~f:argument |> String.concat ~sep:"")
    (if List.exists fields ~f:is_optional then "unit -> " else "")

let make_definition fields buf =
  let parameter (field : Value_record.field) =
    match Value_record.default field with
    | Some { ml; _ } -> Fmt.str "?(%s = %s) " field.name ml
    | None -> Fmt.str "%s%s " (if field.is_option then "?" else "~") field.name
  in
  let names =
    List.map fields ~f:(fun (field : Value_record.field) -> field.name)
  in
  bprintf buf "let make %s%s= { %s }\n\n"
    (List.map fields ~f:parameter |> String.concat ~sep:"")
    (if List.exists fields ~f:is_optional then "() " else "")
    (String.concat ~sep:"; " names)

let gvalue_functions =
  [
    ( "of_value",
      "Gobject.Value.t -> t",
      "The record in a [GValue].\n\n\
       @raise Invalid_argument if the value holds another type.\n\
       @raise Failure if it holds no record." );
    ("to_value", "t -> Gobject.Value.t", "A new [GValue] holding the record.");
    ( "set_closure_arg",
      "Gobject.Closure.argv -> pos:int -> t -> unit",
      "Overwrites the record that a signal passes for its handler to fill in. \
       Generated handlers use this.\n\n\
       @raise Failure once the handler has returned." );
  ]

let gvalue_externals ~ctx (record : gir_record) buf =
  List.iter gvalue_functions ~f:(fun (name, signature, doc) ->
      bprintf buf "external %s : %s = %S\n(** %s *)\n\n" name signature
        (C_stub_value_record.gvalue_stub_name ~ctx
           ~record_name:record.record_name name)
        doc)

let generate ~ctx ~output_mode ?manifest (record : gir_record) buf =
  let fields = Value_record.fields ~ctx record in
  type_declaration ~ctx ~output_mode ?manifest fields buf;
  (match output_mode with
  | Layer1_helpers.Interface -> make_signature fields buf
  | Layer1_helpers.Implementation -> make_definition fields buf);
  Option.iter (fun _ -> gvalue_externals ~ctx record buf) record.glib_get_type
