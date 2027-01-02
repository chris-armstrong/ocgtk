(* C Stub Code Generation - Record Support *)

open Gen_buffer
open Containers
open StdLabels
open Types

(* The GType a record's converters work with; 0 for a record that has none. *)
let get_type_expr (record : gir_record) =
  record.glib_get_type
  |> Option.map (fun get_type -> get_type ^ "()")
  |> Option.value ~default:"0"

(** Generate forward declarations for record converters.

    This function generates declarations only for records in the current
    namespace. External record declarations come from included headers via the
    library-specific <ns>_decls.h files as part of cross-namespace header
    refactoring. *)

(* [with_guards ~ctx ~buf record emit] wraps what [emit] writes in the record's
   OS and version guards. *)
let with_guards ~ctx ~buf (record : gir_record) emit =
  Option.iter
    (fun os -> bprintf buf "%s\n" (C_stub_helpers.os_to_c_guard_open os))
    record.os;
  Option.iter
    (C_stub_helpers.emit_version_guard_open buf
       ~namespace:ctx.namespace.namespace_name)
    record.version;
  emit ();
  Option.iter (fun _ -> Buffer.add_string buf "#endif\n") record.version;
  Option.iter
    (fun os -> bprintf buf "%s\n" (C_stub_helpers.os_to_c_guard_close os))
    record.os

let generate_forward_decls ~ctx ~records =
  let buf = Buffer.create 2048 in
  Buffer.add_string buf
    "/* Record converters. X_copy_to_ml copies a record C keeps, X_adopt_to_ml\n\
    \   takes over one the caller owns, and X_static_to_ml wraps one that C owns\n\
    \   for the life of the program. X_val lends a record to C, and\n\
    \   X_copy_from_ml gives C a copy to keep. */\n";
  List.iter records ~f:(fun (record : gir_record) ->
      let c_type = record.c_type in
      let strategy = Record_ownership.strategy_of_record ~ctx record in
      with_guards ~ctx ~buf record (fun () ->
          if Record_ownership.is_value strategy then
            C_stub_value_record.emit_declarations ~buf ~c_type strategy
          else
            bprintf buf
              "#define %s_val(val) ((%s*)ml_gir_record_ptr_val((val), %S))\n"
              c_type c_type c_type;
          let declare_to_ml name =
            bprintf buf "value %s(const %s *ptr);\n" (name c_type) c_type
          in
          let is_adoptable =
            match strategy with
            | Ts_value_pointers -> false
            | Ts_value _ | Ts_boxed _ | Ts_plain_data | Ts_plain_pointers
            | Ts_c_owned | Ts_none | Ts_string | Ts_gobject | Ts_gvariant
            | Ts_gbytes | Ts_gerror ->
                true
          in
          if is_adoptable then declare_to_ml Record_ownership.adopt_to_ml;
          if Record_ownership.can_copy strategy then begin
            declare_to_ml Record_ownership.copy_to_ml;
            bprintf buf "%s *%s(value val);\n" c_type
              (Record_ownership.copy_from_ml c_type)
          end;
          match strategy with
          | Ts_c_owned -> declare_to_ml Record_ownership.static_to_ml
          | Ts_value_pointers -> declare_to_ml Record_ownership.copy_to_ml
          | Ts_value _ | Ts_boxed _ | Ts_plain_data | Ts_plain_pointers
          | Ts_none | Ts_string | Ts_gobject | Ts_gvariant | Ts_gbytes
          | Ts_gerror ->
              ());
      Buffer.add_string buf "\n");
  Buffer.contents buf

(* These converters to OCaml all return [Val_none] for NULL. *)
let emit_to_ml ~buf ~name ~c_type expr =
  bprintf buf "value %s(const %s *ptr) {\n" name c_type;
  bprintf buf "  if (ptr == NULL) return Val_none;\n";
  bprintf buf "  return %s;\n" expr;
  bprintf buf "}\n\n"

let emit_copy_from_ml ~buf (record : gir_record) =
  let c_type = record.c_type in
  bprintf buf "%s *%s(value val) {\n  return %s;\n}\n\n" c_type
    (Record_ownership.copy_from_ml c_type)
    (Record_ownership.copy_expr ~get_type_func:record.glib_get_type ~c_type
       (c_type ^ "_val(val)"))

let emit_pointer_converters ~buf ~strategy (record : gir_record) =
  let c_type = record.c_type in
  let adopt expr =
    Fmt.str "ml_gir_record_val_ptr_with_type(%s, %s)" (get_type_expr record)
      expr
    |> C_stub_borrow.keeping record
  in
  Buffer.add_string buf (C_stub_borrow.kept_object_function record);
  emit_to_ml ~buf
    ~name:(Record_ownership.adopt_to_ml c_type)
    ~c_type (adopt "ptr");
  match strategy with
  | Ts_boxed _ | Ts_plain_data ->
      emit_to_ml ~buf
        ~name:(Record_ownership.copy_to_ml c_type)
        ~c_type
        (adopt
           (Record_ownership.copy_expr ~get_type_func:record.glib_get_type
              ~c_type "ptr"))
  | Ts_c_owned ->
      emit_to_ml ~buf
        ~name:(Record_ownership.static_to_ml c_type)
        ~c_type "ml_gir_record_val_static(ptr)"
  | Ts_value _ | Ts_value_pointers | Ts_plain_pointers | Ts_none | Ts_string
  | Ts_gobject | Ts_gvariant | Ts_gbytes | Ts_gerror ->
      ()

let generate_record_converters ~ctx ~buf (record : gir_record) =
  let strategy = Record_ownership.strategy_of_record ~ctx record in
  with_guards ~ctx ~buf record (fun () ->
      if Record_ownership.is_value strategy then
        C_stub_value_record.emit_converters ~ctx ~buf record
      else emit_pointer_converters ~buf ~strategy record;
      if Record_ownership.can_copy strategy then emit_copy_from_ml ~buf record);
  bprintf buf "\n"

let generate_record_c_code ~ctx (record : gir_record) =
  let buf = Buffer.create 2048 in

  Buffer.add_string buf
    (C_stub_helpers.generate_c_file_header ~ctx ~class_name:record.record_name
       ());

  generate_record_converters ~ctx ~buf record;

  C_stub_helpers.generate_constructors ~ctx ~c_type:record.c_type
    ~class_name:record.record_name ~buf
    ~generator:C_stub_constructor.generate_c_constructor record.constructors;

  (* Generate methods with version guard wrapping *)
  let generate_record_method_with_guards ~ctx ~c_type meth class_name =
    let base_stub =
      C_stub_method.generate_c_method ~ctx ~c_type meth class_name
    in
    (* For records, apply version guards using the same logic as for class methods *)
    base_stub
  in

  C_stub_helpers.generate_methods ~ctx ~c_type:record.c_type
    ~class_name:record.record_name ~buf
    ~generator:generate_record_method_with_guards ~entity_kind:Filtering.Record
    record.methods;

  (* Emit a get_type wrapper for records registered with the GType system.
     This lets OCaml code pass the GType to APIs like GtkDropTarget.new_. *)
  (match record.glib_get_type with
  | Some get_type_func ->
      let ml_name =
        Utils.ml_type_function_name ~namespace_name:ctx.namespace.namespace_name
          ~class_name:record.record_name "get_type"
      in
      bprintf buf "\nCAMLprim value %s(value unit)\n{\n" ml_name;
      bprintf buf "  CAMLparam1(unit);\n";
      bprintf buf "  CAMLreturn(Val_long(%s()));\n" get_type_func;
      bprintf buf "}\n"
  | None -> ());
  if Record_ownership.is_value_record ~ctx record then
    C_stub_value_record.emit_gvalue_stubs ~ctx ~buf record;

  Buffer.contents buf
