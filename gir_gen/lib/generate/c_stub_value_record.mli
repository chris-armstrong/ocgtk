(** The C converters of a value record (see {!Value_record}).

    [<c_type>_copy_to_ml] builds the OCaml record from a C struct, and
    [<c_type>_from_ml] fills a C struct from an OCaml record. [<c_type>_val] is
    a pointer to a struct on the calling function's stack, filled the same way,
    so stubs use it just as they use the pointer behind any other record.

    A struct that points to other memory has no [<c_type>_val]. The stub
    declares the struct and calls [<c_type>_clear] on it after the C function.
*)

val emit_declarations :
  buf:Buffer.t -> c_type:string -> Types.transfer_strategy -> unit
(** For the namespace's [_decls.h]. *)

val emit_converters :
  ctx:Types.generation_context -> buf:Buffer.t -> Types.gir_record -> unit

val emit_gvalue_stubs :
  ctx:Types.generation_context -> buf:Buffer.t -> Types.gir_record -> unit
(** The stubs behind [of_value], [to_value] and [set_closure_arg]. Nothing for a
    record with no registered type, which no [GValue] can hold. *)

val emit_fallback_gvalue_stubs :
  buf:Buffer.t ->
  ctx:Types.generation_context ->
  version:Version_guard.version ->
  Types.gir_record ->
  unit
(** The same stubs for a library too old to have the record. Each raises. *)

val gvalue_stub_name :
  ctx:Types.generation_context -> record_name:string -> string -> string
(** [gvalue_stub_name ~ctx ~record_name "of_value"] is the C name of a stub. *)
