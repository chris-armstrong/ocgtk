(** C Stub Code Generation - Record Support *)

val generate_forward_decls :
  ctx:Types.generation_context -> records:Types.gir_record list -> string
(** [generate_forward_decls ~ctx ~records] declares each record's converters:
    see [Record_ownership] for what they do and which a record has. *)

val generate_record_converters :
  ctx:Types.generation_context -> buf:Buffer.t -> Types.gir_record -> unit
(** [generate_record_converters ~ctx ~buf record] writes the definitions of the
    converters [generate_forward_decls] declares. *)

val generate_record_c_code :
  ctx:Types.generation_context -> Types.gir_record -> string
(** [generate_record_c_code ~ctx record] generates the complete C code for a
    record, including conversion functions, constructors, and methods. *)
