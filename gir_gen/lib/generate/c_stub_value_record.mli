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

(** {1 Conversions of one field}

    Shared with the accessors of the records that are C pointers. In each, [ptr]
    is the C variable that points to the struct. *)

val display_name : ctx:Types.generation_context -> Types.gir_record -> string
(** What an error message calls the record. *)

val field_label : record_label:string -> Value_record.field -> string

val store_shape :
  record_label:string ->
  store:(string -> string) ->
  Value_record.field ->
  string ->
  string
(** [store_shape ~record_label ~store field expr] is the statements that convert
    the C expression [expr] and [store] the result. *)

val needs_item : Value_record.field -> bool
(** Whether those statements use a rooted local called [item]. *)

val element_from_ml : label:string -> Value_record.element -> string -> string
(** The C expression for an OCaml value. It raises, naming [label], for an
    integer that doesn't fit. *)

val pointer_from_ml :
  consumed:bool ->
  Value_record.field ->
  Value_record.pointer ->
  string ->
  string
(** The C expression for the pointer of a string, an array of strings or a
    reference. A string is always a copy. A record is one if it is [~consumed]:
    the struct will own it. *)

val counted_length : length:string -> string -> string
(** [counted_length ~length expr] declares [length], the number of elements in
    the array [expr], which the struct's field [~length] holds. *)

val fill_array :
  label:string ->
  size:string ->
  Value_record.element ->
  source:string ->
  string ->
  string
(** [fill_array ~label ~size element ~source target] copies the OCaml array
    [source] to the C array [target]. It raises, naming [label], unless there
    are [size] elements. *)

val with_field_guard :
  ctx:Types.generation_context ->
  buf:Buffer.t ->
  ?missing:string ->
  Value_record.field ->
  string ->
  unit
(** Writes the statements, or [missing] for a library older than the field. *)

(** {1 GValues} *)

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
  ctx:Types.generation_context -> Types.gir_record -> string -> string
(** [gvalue_stub_name ~ctx record "of_value"] is the C name of a stub. *)
