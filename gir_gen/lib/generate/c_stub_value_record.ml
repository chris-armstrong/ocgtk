open Gen_buffer
open Containers
open StdLabels
open Types
open Value_record

let emit_declarations ~buf ~c_type =
  let fill = Record_ownership.fill_from_ml c_type in
  bprintf buf "%s *%s(value val, %s *out);\n" c_type fill c_type;
  bprintf buf "#define %s_val(val) %s((val), &(%s){0})\n" c_type fill c_type

(* What an error message calls the record *)
let display_name ~ctx (record : gir_record) =
  Fmt.str "%s.%s" ctx.namespace.namespace_name record.record_name

let is_float = function
  | Scalar { mapping; _ } -> String.equal mapping.ocaml_type "float"
  | Flag | Nested _ -> false

(* ========== C to OCaml ========== *)

(* An expression of type [value] *)
let element_to_ml element expr =
  match element with
  | Flag -> Fmt.str "Val_bool(%s)" expr
  | Scalar { mapping; _ } -> Fmt.str "%s(%s)" mapping.c_to_ml expr
  | Nested mapping -> Fmt.str "%s(&%s)" mapping.c_to_ml expr

let store_array ~size element expr =
  let alloc, store =
    if is_float element then
      ( Fmt.str "caml_alloc_float_array(%d)" size,
        Fmt.str "Store_double_array_field(item, i, %s[i]);" expr )
    else
      ( Fmt.str "caml_alloc(%d, 0)" size,
        Fmt.str "Store_field(item, i, %s);"
          (element_to_ml element (expr ^ "[i]")) )
  in
  Fmt.str "  item = %s;\n  for (int i = 0; i < %d; i++) %s\n" alloc size store

(* Emits [present], or [missing] when the library is older than the field *)
let with_field_guard ~ctx ~buf ?missing (field : field) present =
  match field.gir.field_version with
  | None -> Buffer.add_string buf present
  | Some version ->
      let namespace =
        Option.value field.gir.field_version_namespace
          ~default:ctx.namespace.namespace_name
      in
      let guard =
        Result.bind
          (Version_guard.parse_version version)
          (Version_guard.emit_c_guard namespace ~is_opening:true)
        |> Result.fold ~ok:Fun.id ~error:failwith
      in
      bprintf buf "%s\n%s" guard present;
      Option.iter (bprintf buf "#else\n%s") missing;
      Buffer.add_string buf "#endif\n"

let store_field ~ctx ~buf ~is_flat index (field : field) =
  let expr = "ptr->" ^ field.gir.field_name in
  let store = Fmt.str "  Store_field(result, %d, %s);\n" index in
  let store_float =
    Fmt.str "  Store_double_flat_field(result, %d, %s);\n" index
  in
  let present =
    match field.shape with
    | One _ when is_flat -> store_float expr
    | One element -> store (element_to_ml element expr)
    | Fixed_array { size; element } ->
        store_array ~size element expr ^ store "item"
  in
  let missing =
    Value_record.default field
    |> Option.map (fun { c; _ } -> if is_flat then store_float c else store c)
  in
  with_field_guard ~ctx ~buf ?missing field present

let emit_copy_to_ml ~ctx ~buf (record : gir_record) fields =
  let c_type = record.c_type in
  let is_flat = Value_record.is_flat fields in
  let has_array =
    List.exists fields ~f:(fun field ->
        match field.shape with Fixed_array _ -> true | One _ -> false)
  in
  bprintf buf "value %s(const %s *ptr) {\n"
    (Record_ownership.copy_to_ml c_type)
    c_type;
  bprintf buf "  if (ptr == NULL) ml_raise_null_record(%S);\n"
    (display_name ~ctx record);
  Buffer.add_string buf "  CAMLparam0();\n";
  Buffer.add_string buf
    (if has_array then "  CAMLlocal2(result, item);\n"
     else "  CAMLlocal1(result);\n");
  let size = List.length fields in
  if is_flat then
    bprintf buf "  result = caml_alloc(%d * Double_wosize, Double_array_tag);\n"
      size
  else bprintf buf "  result = caml_alloc(%d, 0);\n" size;
  List.iteri fields ~f:(store_field ~ctx ~buf ~is_flat);
  Buffer.add_string buf "  CAMLreturn(result);\n}\n\n"

(* ========== OCaml to C ========== *)

let element_from_ml ~label element expr =
  match element with
  | Flag -> Fmt.str "Bool_val(%s)" expr
  | Scalar { range = Some (min, max); _ } ->
      Fmt.str "ml_int_in_range(%s, %s, %s, %S)" expr min max label
  | Scalar { mapping; range = None } -> Fmt.str "%s(%s)" mapping.ml_to_c expr
  | Nested mapping -> Fmt.str "*%s(%s)" mapping.ml_to_c expr

let read_field ~record_label ~is_flat index (field : field) =
  let name = field.gir.field_name in
  let label = record_label ^ "." ^ name in
  let source = Fmt.str "Field(val, %d)" index in
  match field.shape with
  | One _ when is_flat ->
      `Initializer
        (Fmt.str "    .%s = Double_flat_field(val, %d),\n" name index)
  | One element ->
      `Initializer
        (Fmt.str "    .%s = %s,\n" name (element_from_ml ~label element source))
  | Fixed_array { size; element } ->
      let item =
        if is_float element then Fmt.str "Double_array_field(%s, i)" source
        else element_from_ml ~label element (Fmt.str "Field(%s, i)" source)
      in
      `Statement
        (Fmt.str
           "  ml_check_array_length(%s, %d, %S);\n\
           \  for (int i = 0; i < %d; i++) out->%s[i] = %s;\n"
           source size label size name item)

let emit_from_ml ~ctx ~buf (record : gir_record) fields =
  let c_type = record.c_type in
  let is_flat = Value_record.is_flat fields in
  let record_label = display_name ~ctx record in
  let initializers, statements =
    List.mapi fields ~f:(fun index field ->
        (field, read_field ~record_label ~is_flat index field))
    |> List.partition_map ~f:(function
      | field, `Initializer code -> Either.Left (field, code)
      | field, `Statement code -> Either.Right (field, code))
  in
  let emit =
    List.iter ~f:(fun (field, code) -> with_field_guard ~ctx ~buf field code)
  in
  bprintf buf "%s *%s(value val, %s *out) {\n" c_type
    (Record_ownership.fill_from_ml c_type)
    c_type;
  if List.is_empty initializers then bprintf buf "  *out = (%s){0};\n" c_type
  else begin
    bprintf buf "  *out = (%s){\n" c_type;
    emit initializers;
    Buffer.add_string buf "  };\n"
  end;
  emit statements;
  Buffer.add_string buf "  return out;\n}\n\n"

let emit_converters ~ctx ~buf (record : gir_record) =
  let c_type = record.c_type in
  let fields = Value_record.fields ~ctx record in
  emit_copy_to_ml ~ctx ~buf record fields;
  emit_from_ml ~ctx ~buf record fields;
  let free, copy =
    match record.glib_get_type with
    | Some get_type ->
        ( Fmt.str "g_boxed_free(%s(), (gpointer)ptr)" get_type,
          Fmt.str "g_boxed_copy(%s(), %s_val(val))" get_type c_type )
    | None ->
        ( "g_free((gpointer)ptr)",
          Fmt.str "ml_gir_record_dup(%s_val(val), sizeof(%s))" c_type c_type )
  in
  bprintf buf
    "value %s(const %s *ptr) {\n\
    \  value result = %s(ptr);\n\
    \  %s;\n\
    \  return result;\n\
     }\n\n"
    (Record_ownership.adopt_to_ml c_type)
    c_type
    (Record_ownership.copy_to_ml c_type)
    free;
  bprintf buf "%s *%s(value val) {\n  return %s;\n}\n\n" c_type
    (Record_ownership.copy_from_ml c_type)
    copy

(* ========== GValue stubs ========== *)

let gvalue_stub_name ~ctx ~record_name name =
  Fmt.str "ml_%s_%s_%s"
    (Utils.to_snake_case ctx.namespace.namespace_name)
    (Utils.to_snake_case record_name)
    name

type gvalue_stub = {
  suffix : string;
  params : string list;
  body : get_type:string -> c_type:string -> string;
}

let gvalue_stubs =
  [
    {
      suffix = "of_value";
      params = [ "gvalue" ];
      body =
        (fun ~get_type ~c_type ->
          Fmt.str "  CAMLreturn(%s(ml_gvalue_boxed_ptr(gvalue, %s())));\n"
            (Record_ownership.copy_to_ml c_type)
            get_type);
    };
    {
      suffix = "to_value";
      params = [ "val" ];
      body =
        (fun ~get_type ~c_type ->
          Fmt.str "  CAMLreturn(ml_gvalue_of_boxed_ptr(%s(), %s_val(val)));\n"
            get_type c_type);
    };
    {
      suffix = "set_closure_arg";
      params = [ "argv"; "pos"; "val" ];
      body =
        (fun ~get_type ~c_type ->
          Fmt.str
            "  %s *target = ml_closure_boxed_arg(argv, pos, %s());\n\
            \  *target = *%s_val(val);\n\
            \  CAMLreturn(Val_unit);\n"
            c_type get_type c_type);
    };
  ]

let emit_gvalue_stubs ~ctx ~buf (record : gir_record) =
  Option.iter
    (fun get_type ->
      List.iter gvalue_stubs ~f:(fun { suffix; params; body } ->
          bprintf buf "\nCAMLprim value %s(%s)\n{\n  CAMLparam%d(%s);\n%s}\n"
            (gvalue_stub_name ~ctx ~record_name:record.record_name suffix)
            (List.map params ~f:(fun p -> "value " ^ p)
            |> String.concat ~sep:", ")
            (List.length params)
            (String.concat ~sep:", " params)
            (body ~get_type ~c_type:record.c_type)))
    record.glib_get_type

let emit_fallback_gvalue_stubs ~buf ~ctx ~version (record : gir_record) =
  Option.iter
    (fun _ ->
      List.iter gvalue_stubs ~f:(fun { suffix; params; _ } ->
          C_stub_helpers.emit_failwith_stub_core
            ~ml_name:
              (gvalue_stub_name ~ctx ~record_name:record.record_name suffix)
            ~params:(List.map params ~f:(fun p -> "value " ^ p))
            ~param_names:params ~param_count_for_caml:(List.length params)
            ~failwith_msg:
              (Fmt.str "%s requires %s >= %s" record.record_name
                 (C_stub_helpers.namespace_display_name
                    ctx.namespace.namespace_name)
                 (C_stub_helpers.format_version_for_message version))
          |> Buffer.add_string buf))
    record.glib_get_type
