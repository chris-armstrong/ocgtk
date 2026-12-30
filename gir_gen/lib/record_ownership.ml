open Containers
open StdLabels
open Types

let copy_to_ml c_type = c_type ^ "_copy_to_ml"
let adopt_to_ml c_type = c_type ^ "_adopt_to_ml"
let static_to_ml c_type = c_type ^ "_static_to_ml"
let copy_from_ml c_type = c_type ^ "_copy_from_ml"
let fill_from_ml c_type = c_type ^ "_from_ml"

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
      (not (Gir_type_pred.is_pointer gir_type))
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
    | Some (Crt_Record { layout = Rl_value | Rl_private_data; _ }) -> true
    | Some (Crt_Record { layout = Rl_opaque | Rl_pointers; _ }) -> false
    | Some (Crt_Class _ | Crt_Interface | Crt_Constant) | None -> false

let layout ~ctx (record : gir_record) =
  if record.opaque then Rl_opaque
  else if not (is_plain_data ~ctx record) then Rl_pointers
  else if List.exists record.fields ~f:(fun field -> field.is_private) then
    Rl_private_data
  else Rl_value

let is_value_record ~ctx record =
  match layout ~ctx record with
  | Rl_value -> true
  | Rl_opaque | Rl_pointers | Rl_private_data -> false

let strategy ~get_type_func layout =
  match (layout, get_type_func) with
  | Rl_value, _ -> Ts_value get_type_func
  | (Rl_opaque | Rl_pointers | Rl_private_data), Some get_type ->
      Ts_boxed get_type
  | Rl_opaque, None -> Ts_c_owned
  | Rl_pointers, None -> Ts_plain_pointers
  | Rl_private_data, None -> Ts_plain_data

let strategy_of_record ~ctx (record : gir_record) =
  strategy ~get_type_func:record.glib_get_type (layout ~ctx record)

let is_value = function
  | Ts_value _ -> true
  | Ts_none | Ts_gobject | Ts_boxed _ | Ts_plain_data | Ts_plain_pointers
  | Ts_c_owned | Ts_gvariant ->
      false

let copy_expr ~get_type_func ~c_type pointer =
  match get_type_func with
  | Some get_type -> Fmt.str "g_boxed_copy(%s(), %s)" get_type pointer
  | None -> Fmt.str "ml_gir_record_dup(%s, sizeof(%s))" pointer c_type

let can_copy = function
  | Ts_value _ | Ts_boxed _ | Ts_plain_data -> true
  | Ts_plain_pointers | Ts_c_owned | Ts_none | Ts_gobject | Ts_gvariant -> false

(* A [Ts_plain_pointers] record has no copy converter. Naming it anyway makes
   the C compiler reject a stub that would wrap a borrowed one. *)
let borrowed_to_ml ~c_type = function
  | Ts_c_owned -> static_to_ml c_type
  | Ts_value _ | Ts_boxed _ | Ts_plain_data | Ts_plain_pointers | Ts_none
  | Ts_gobject | Ts_gvariant ->
      copy_to_ml c_type

let is_owned = function
  | TransferFull | TransferContainer | TransferFloating -> true
  | TransferNone -> false

let c_to_ml_converter ~owned (mapping : type_mapping) =
  match mapping.transfer_strategy with
  | Ts_value _ | Ts_boxed _ | Ts_plain_data | Ts_plain_pointers | Ts_c_owned ->
      if owned then adopt_to_ml mapping.c_type
      else borrowed_to_ml ~c_type:mapping.c_type mapping.transfer_strategy
  | Ts_none | Ts_gobject | Ts_gvariant -> mapping.c_to_ml

let element_to_ml ~owned (mapping : type_mapping) expr =
  let converter = c_to_ml_converter ~owned mapping in
  match mapping.transfer_strategy with
  | Ts_gobject when not owned -> Fmt.str "%s(g_object_ref(%s))" converter expr
  | Ts_gvariant when not owned -> Fmt.str "%s(g_variant_ref(%s))" converter expr
  | Ts_gobject | Ts_gvariant | Ts_value _ | Ts_boxed _ | Ts_plain_data
  | Ts_plain_pointers | Ts_c_owned | Ts_none ->
      Fmt.str "%s(%s)" converter expr

let ml_to_c_converter ~consumed (mapping : type_mapping) =
  if consumed && can_copy mapping.transfer_strategy then
    copy_from_ml mapping.c_type
  else mapping.ml_to_c
