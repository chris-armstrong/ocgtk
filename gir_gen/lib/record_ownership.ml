open Containers
open StdLabels
open Types

let copy_to_ml c_type = c_type ^ "_copy_to_ml"
let adopt_to_ml c_type = c_type ^ "_adopt_to_ml"
let static_to_ml c_type = c_type ^ "_static_to_ml"
let copy_from_ml c_type = c_type ^ "_copy_from_ml"
let fill_from_ml c_type = c_type ^ "_from_ml"
let clear c_type = c_type ^ "_clear"

(* [GlyphUnit] and [Glyph] are Pango's aliases of integer types; GIR gives no
   way to resolve an alias from the field that uses it. *)
let numeric_types =
  [
    "gboolean";
    "gchar";
    "guchar";
    "gint";
    "guint";
    "gint8";
    "guint8";
    "gint16";
    "guint16";
    "gint32";
    "guint32";
    "gint64";
    "guint64";
    "gshort";
    "gushort";
    "glong";
    "gulong";
    "gsize";
    "gssize";
    "gunichar";
    "gfloat";
    "gdouble";
    "GType";
    "GlyphUnit";
    "Glyph";
  ]

let is_pointer (gir_type : gir_type) =
  Option.exists (fun c_type -> String.contains c_type '*') gir_type.c_type

let is_same_ns_enum ~ctx name =
  List.exists ctx.enums ~f:(fun (e : gir_enum) -> String.equal e.enum_name name)
  || List.exists ctx.bitfields ~f:(fun (b : gir_bitfield) ->
      String.equal b.bitfield_name name)

let find_cross_reference ~ctx ~namespace name =
  let open Option in
  let* references = StringMap.find_opt namespace ctx.cross_references in
  let+ entity = StringMap.find_opt name references.ncr_entities in
  entity.cr_type

let rec is_plain_data ~ctx (record : gir_record) =
  (not record.opaque) && (not record.disguised)
  && (not (List.is_empty record.fields))
  && List.for_all record.fields ~f:(fun (field : gir_record_field) ->
      Option.exists (is_plain_type ~ctx) field.field_type)

and is_plain_type ~ctx (gir_type : gir_type) =
  match gir_type.array with
  | Some { fixed_size = Some _; element_type; _ } ->
      is_plain_type ~ctx element_type
  | Some { fixed_size = None; _ } -> false
  | None ->
      (not (is_pointer gir_type))
      && (List.mem gir_type.name ~set:numeric_types
         || is_plain_entity ~ctx gir_type.name)

and is_plain_entity ~ctx type_name =
  let namespace, name = Utils.name_to_parts ~ctx type_name in
  if String.equal namespace ctx.namespace.namespace_name then
    is_same_ns_enum ~ctx name
    || List.exists ctx.records ~f:(fun (r : gir_record) ->
        String.equal r.record_name name && is_plain_data ~ctx r)
  else
    match find_cross_reference ~ctx ~namespace name with
    | Some (Crt_Enum | Crt_Bitfield) -> true
    | Some (Crt_Record { plain_data; _ }) -> plain_data
    | Some (Crt_Class _ | Crt_Interface | Crt_Constant) | None -> false

let is_public_plain_data ~ctx (record : gir_record) =
  is_plain_data ~ctx record
  && not (List.exists record.fields ~f:(fun field -> field.is_private))

type pointer = String | String_array | Reference

let is_single_pointer (gir_type : gir_type) =
  Option.exists
    (fun c_type ->
      List.length (String.split_on_char ~sep:'*' c_type) = 2
      && String.ends_with ~suffix:"*" c_type)
    gir_type.c_type

let is_string (gir_type : gir_type) =
  List.mem gir_type.name ~set:[ "utf8"; "filename" ]
  && is_single_pointer gir_type

(* A pointer to a value record is not one of these, because there is no C
   struct to lend. *)
let is_reference ~ctx (gir_type : gir_type) =
  let namespace, name = Utils.name_to_parts ~ctx gir_type.name in
  let is_known =
    if String.equal namespace ctx.namespace.namespace_name then
      List.exists ctx.classes ~f:(fun (c : gir_class) ->
          String.equal c.class_name name)
      || List.exists ctx.interfaces ~f:(fun (i : gir_interface) ->
          String.equal i.interface_name name)
      || List.exists ctx.records ~f:(fun (r : gir_record) ->
          String.equal r.record_name name
          && Option.is_some r.glib_get_type
          && not (is_public_plain_data ~ctx r))
    else
      match find_cross_reference ~ctx ~namespace name with
      | Some (Crt_Class _ | Crt_Interface) -> true
      | Some (Crt_Record { get_type_func; value_record; _ }) ->
          Option.is_some get_type_func && not value_record
      | Some (Crt_Enum | Crt_Bitfield | Crt_Constant) | None -> false
  in
  is_known && is_single_pointer gir_type

let pointer_field ~ctx (gir_type : gir_type) =
  match gir_type.array with
  | Some { length = None; fixed_size = None; element_type; _ }
    when is_string element_type ->
      Some String_array
  | Some _ -> None
  | None ->
      if is_string gir_type then Some String
      else if is_reference ~ctx gir_type then Some Reference
      else None

let has_convertible_fields ~ctx (record : gir_record) =
  let is_convertible (field : gir_record_field) =
    (not field.is_private)
    && Option.exists
         (fun gir_type ->
           is_plain_type ~ctx gir_type
           || Option.is_some (pointer_field ~ctx gir_type))
         field.field_type
  in
  (not record.opaque) && (not record.disguised)
  && (not (List.is_empty record.fields))
  && List.for_all record.fields ~f:is_convertible

let is_value_record ~ctx (record : gir_record) =
  is_public_plain_data ~ctx record
  || (Option.is_none record.glib_get_type && has_convertible_fields ~ctx record)

let strategy ~opaque ~get_type_func ~plain_data ~value_record =
  match get_type_func with
  | None when value_record && not plain_data -> Ts_value_pointers
  | _ when value_record -> Ts_value get_type_func
  | Some get_type -> Ts_boxed get_type
  | None ->
      if opaque then Ts_c_owned
      else if plain_data then Ts_plain_data
      else Ts_plain_pointers

let strategy_of_record ~ctx (record : gir_record) =
  strategy ~opaque:record.opaque ~get_type_func:record.glib_get_type
    ~plain_data:(is_plain_data ~ctx record)
    ~value_record:(is_value_record ~ctx record)

let is_value_mapping (mapping : type_mapping) =
  match mapping.transfer_strategy with
  | Ts_value _ | Ts_value_pointers -> true
  | Ts_none | Ts_gobject | Ts_boxed _ | Ts_plain_data | Ts_plain_pointers
  | Ts_c_owned | Ts_gvariant ->
      false

let needs_clearing (mapping : type_mapping) =
  match mapping.transfer_strategy with
  | Ts_value_pointers -> true
  | Ts_value _ | Ts_none | Ts_gobject | Ts_boxed _ | Ts_plain_data
  | Ts_plain_pointers | Ts_c_owned | Ts_gvariant ->
      false

let can_copy = function
  | Ts_value _ | Ts_boxed _ | Ts_plain_data -> true
  | Ts_value_pointers | Ts_plain_pointers | Ts_c_owned | Ts_none | Ts_gobject
  | Ts_gvariant ->
      false

(* A [Ts_plain_pointers] record has no copy converter. Naming it anyway makes
   the C compiler reject a stub that would wrap a borrowed one. *)
let borrowed_to_ml ~c_type = function
  | Ts_c_owned -> static_to_ml c_type
  | Ts_value _ | Ts_value_pointers | Ts_boxed _ | Ts_plain_data
  | Ts_plain_pointers | Ts_none | Ts_gobject | Ts_gvariant ->
      copy_to_ml c_type

let is_owned = function
  | TransferFull | TransferContainer | TransferFloating -> true
  | TransferNone -> false

let c_to_ml_converter ~owned (mapping : type_mapping) =
  match mapping.transfer_strategy with
  | Ts_value _ | Ts_value_pointers | Ts_boxed _ | Ts_plain_data
  | Ts_plain_pointers | Ts_c_owned ->
      if owned then adopt_to_ml mapping.c_type
      else borrowed_to_ml ~c_type:mapping.c_type mapping.transfer_strategy
  | Ts_none | Ts_gobject | Ts_gvariant -> mapping.c_to_ml

let element_to_ml ~owned (mapping : type_mapping) expr =
  let converter = c_to_ml_converter ~owned mapping in
  match mapping.transfer_strategy with
  | Ts_gobject when not owned -> Fmt.str "%s(g_object_ref(%s))" converter expr
  | Ts_gvariant when not owned -> Fmt.str "%s(g_variant_ref(%s))" converter expr
  | Ts_gobject | Ts_gvariant | Ts_value _ | Ts_value_pointers | Ts_boxed _
  | Ts_plain_data | Ts_plain_pointers | Ts_c_owned | Ts_none ->
      Fmt.str "%s(%s)" converter expr

let ml_to_c_converter ~consumed (mapping : type_mapping) =
  if consumed && can_copy mapping.transfer_strategy then
    copy_from_ml mapping.c_type
  else mapping.ml_to_c
