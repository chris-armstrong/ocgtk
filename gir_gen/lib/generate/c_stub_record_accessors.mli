(** Generates the C functions that read and change the fields of a C struct for
    OCaml.

    The program calls {!emit_stubs} for each record, or {!emit_fallback_stubs}
    in the part of the file for libraries that are too old to have it.
    {!Layer1_record_accessors} uses the stub names to declare the functions in
    OCaml.

    {!Record_accessors} decides which functions there are. *)

val getter_stub_name :
  ctx:Types.generation_context ->
  class_name:string ->
  Value_record.field ->
  string

val setter_stub_name :
  ctx:Types.generation_context ->
  class_name:string ->
  Value_record.field ->
  string

val copy_stub_name : ctx:Types.generation_context -> class_name:string -> string

val zero_stub_name : ctx:Types.generation_context -> class_name:string -> string
(** Makes a record whose fields are all zero, for [make] to fill in. *)

val emit_stubs :
  ctx:Types.generation_context -> buf:Buffer.t -> Types.entity -> unit
(** @raise Failure for a setter that would have to own a pointer it can't. *)

val emit_fallback_stubs :
  ctx:Types.generation_context ->
  buf:Buffer.t ->
  version:Version_guard.version ->
  Types.entity ->
  unit
(** The same stubs for a library too old to have the record. Each raises. *)
