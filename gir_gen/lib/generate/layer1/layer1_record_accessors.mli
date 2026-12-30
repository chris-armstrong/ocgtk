(** The OCaml declarations of {!Record_accessors}. *)

val getter :
  ctx:Types.generation_context ->
  class_name:string ->
  buf:Buffer.t ->
  Value_record.field ->
  string ->
  unit
(** [getter ~ctx ~class_name ~buf field name] declares the [external]. *)

val getter_doc :
  ctx:Types.generation_context -> Value_record.field -> Doc_emit.t option

val setters :
  ctx:Types.generation_context ->
  output_mode:Layer1_helpers.output_mode ->
  class_name:string ->
  buf:Buffer.t ->
  Record_accessors.t ->
  unit
(** Everything but the getters: the setters, [update], [copy] and [make]. *)

val generate :
  ctx:Types.generation_context ->
  output_mode:Layer1_helpers.output_mode ->
  class_name:string ->
  buf:Buffer.t ->
  Record_accessors.t ->
  unit
