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
  | Scalar { mapping; _ } -> C_float_array.is_float mapping
  | Flag | Nested _ -> false

(* ========== C to OCaml ========== *)

(* An expression of type [value] *)
let element_to_ml element expr =
  match element with
  | Flag -> Fmt.str "Val_bool(%s)" expr
  | Scalar { mapping; _ } -> Fmt.str "%s(%s)" mapping.c_to_ml expr
  | Nested mapping -> Fmt.str "%s(&%s)" mapping.c_to_ml expr

let store_array ~size element expr =
  let is_float = is_float element in
  let item = expr ^ "[i]" in
  Fmt.str "  item = %s;\n  for (int i = 0; i < %d; i++) %s\n"
    (C_float_array.alloc ~is_float (string_of_int size))
    size
    (C_float_array.store ~is_float "item"
       (if is_float then item else element_to_ml element item))

(* Emits [present], or [missing] when the library is older than the field *)
let with_field_guard ~ctx ~buf ?missing (field : field) present =
  match Value_record.required_version ~ctx field with
  | None -> Buffer.add_string buf present
  | Some (namespace, version) ->
      C_stub_helpers.emit_version_guard_open buf ~namespace version;
      Buffer.add_string buf present;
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
        C_float_array.get ~is_float:(is_float element)
          ~convert:(element_from_ml ~label element)
          source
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
  let free =
    match record.glib_get_type with
    | Some get_type -> Fmt.str "g_boxed_free(%s(), (gpointer)ptr)" get_type
    | None -> "g_free((gpointer)ptr)"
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
    free

(* ========== GValue stubs ========== *)

let gvalue_stub_name ~ctx (record : gir_record) =
  Utils.ml_type_function_name ~namespace_name:ctx.namespace.namespace_name
    ~class_name:record.record_name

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
            (gvalue_stub_name ~ctx record suffix)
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
          C_stub_helpers.emit_version_fallback_stub ~ctx
            ~class_name:record.record_name ~version
            ~ml_name:(gvalue_stub_name ~ctx record suffix)
            ~param_names:params
          |> Buffer.add_string buf))
    record.glib_get_type
