open StdLabels
open Types
module Field = C_stub_value_record

let stub_name ~ctx ~class_name name =
  Utils.ml_type_function_name ~namespace_name:ctx.namespace.namespace_name
    ~class_name name

(* [field] keeps these apart from the methods' stubs, which are named after C
   functions such as [pango_layout_line_get_length]. *)
let field_stub_name ~ctx ~class_name prefix (field : Value_record.field) =
  stub_name ~ctx ~class_name (prefix ^ Utils.to_snake_case field.gir.field_name)

let getter_stub_name ~ctx ~class_name field =
  field_stub_name ~ctx ~class_name "field_get_" field

let setter_stub_name ~ctx ~class_name field =
  field_stub_name ~ctx ~class_name "field_set_" field

let copy_stub_name ~ctx ~class_name = stub_name ~ctx ~class_name "field_copy"
let zero_stub_name ~ctx ~class_name = stub_name ~ctx ~class_name "field_zero"

let guarded ~ctx ?missing field statements =
  let buf = Buffer.create 256 in
  Field.with_field_guard ~ctx ~buf ?missing field statements;
  Buffer.contents buf

(* ========== Getters ========== *)

(* Declares [ptr], which nothing uses when the library lacks the field. *)
let declare_pointer ~qualifier ~c_type (field : Value_record.field) =
  Fmt.str "  %s%s *ptr = %s_val(self);\n%s" qualifier c_type c_type
    (if Option.is_some field.gir.field_version then "  (void)ptr;\n" else "")

let getter_body ~ctx ~c_type ~record_label (field : Value_record.field) =
  let store = Fmt.str "  result = %s;\n" in
  let missing =
    Value_record.default field
    |> Option.map (fun ({ c; _ } : Value_record.default) ->
        store
          (if String.equal field.ocaml_type "float" then
             Fmt.str "caml_copy_double(%s)" c
           else c))
  in
  Fmt.str "%s%s%s  CAMLreturn(result);\n"
    (if Field.needs_item field then "  CAMLlocal2(result, item);\n"
     else "  CAMLlocal1(result);\n")
    (declare_pointer ~qualifier:"const " ~c_type field)
    (Field.store_shape ~record_label ~store field
       ("ptr->" ^ field.gir.field_name)
    |> guarded ~ctx ?missing field)

(* ========== Setters ========== *)

(* The record owns what the field points to, so the setter frees the old value
   once it has its own copy of the new one. *)
let replace_pointer ~target ~c_type ~copy ~free =
  Fmt.str "  %s *copy = %s;\n  %s;\n  %s = copy;\n" c_type copy free target

let setter_statements ~record_label (field : Value_record.field) =
  let label = Field.field_label ~record_label field in
  let target = "ptr->" ^ field.gir.field_name in
  let unsupported () =
    Fmt.failwith "%s can't have a setter: mark the field (readonly)" label
  in
  match field.shape with
  | One (Nested mapping) when Record_ownership.needs_clearing mapping ->
      unsupported ()
  | One element ->
      Fmt.str "  %s = %s;\n" target (Field.element_from_ml ~label element "val")
  | Fixed_array { size; element } ->
      Field.fill_array ~label ~size:(string_of_int size) element ~source:"val"
        target
  (* The struct can have other arrays of this length, so it stays the same. *)
  | Pointer (Counted_array { length; element }) ->
      Field.counted_length ~length target
      ^ Field.fill_array ~label ~size:"length" element ~source:"val" target
  | Pointer (String as pointer) ->
      replace_pointer ~target ~c_type:"char"
        ~copy:(Field.pointer_from_ml ~consumed:true field pointer "val")
        ~free:(Fmt.str "g_free((gpointer)%s)" target)
  | Pointer
      (Reference { transfer_strategy = Ts_boxed get_type; c_type; _ } as pointer)
    ->
      replace_pointer ~target ~c_type
        ~copy:(Field.pointer_from_ml ~consumed:true field pointer "val")
        ~free:
          (Fmt.str "if (%s != NULL) g_boxed_free(%s(), (gpointer)%s)" target
             get_type target)
  | Pointer (String_array | Reference _ | Reference_array _) -> unsupported ()

let setter_body ~ctx ~c_type ~record_label field =
  Fmt.str "%s%s  CAMLreturn(Val_unit);\n"
    (declare_pointer ~qualifier:"" ~c_type field)
    (setter_statements ~record_label field |> guarded ~ctx field)

(* ========== All stubs of a record ========== *)

let stubs ~ctx (entity : entity) : C_stub_helpers.fixed_stub list =
  let { accessors; has_copy; has_make; has_update = _ } : Record_accessors.t =
    Record_accessors.find ~ctx ~c_type:entity.c_type
  in
  let class_name = entity.name in
  let c_type = entity.c_type in
  let record_label = Fmt.str "%s.%s" ctx.namespace.namespace_name class_name in
  let accessor_stubs ({ field; getter; setter } : Record_accessors.accessor) =
    [
      Option.map
        (fun _ ->
          {
            C_stub_helpers.ml_name = getter_stub_name ~ctx ~class_name field;
            params = [ "self" ];
            body = lazy (getter_body ~ctx ~c_type ~record_label field);
          })
        getter;
      Option.map
        (fun _ ->
          {
            C_stub_helpers.ml_name = setter_stub_name ~ctx ~class_name field;
            params = [ "self"; "val" ];
            body = lazy (setter_body ~ctx ~c_type ~record_label field);
          })
        setter;
    ]
    |> List.filter_map ~f:Fun.id
  in
  let copy_to_ml = Record_ownership.copy_to_ml c_type in
  let copy =
    {
      C_stub_helpers.ml_name = copy_stub_name ~ctx ~class_name;
      params = [ "self" ];
      body =
        lazy
          (Type_mappings.find_record_by_c_type ~ctx c_type
          |> Option.fold ~none:"" ~some:C_stub_borrow.copy_body);
    }
  in
  let zero =
    {
      C_stub_helpers.ml_name = zero_stub_name ~ctx ~class_name;
      params = [ "unit" ];
      body =
        lazy
          (Fmt.str "  %s zero = {0};\n  CAMLreturn(%s(&zero));\n" c_type
             copy_to_ml);
    }
  in
  List.concat_map accessors ~f:accessor_stubs
  @ (if has_copy then [ copy ] else [])
  @ if has_make then [ zero ] else []

let emit_stubs ~ctx ~buf entity =
  List.iter (stubs ~ctx entity) ~f:(C_stub_helpers.emit_fixed_stub ~buf)

let emit_fallback_stubs ~ctx ~buf ~version (entity : entity) =
  List.iter (stubs ~ctx entity)
    ~f:
      (C_stub_helpers.emit_fixed_fallback_stub ~ctx ~buf ~class_name:entity.name
         ~version)
