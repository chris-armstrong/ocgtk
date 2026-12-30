(** The OCaml side of a value record (see {!Value_record}): its type, [make],
    and its [GValue] conversions. *)

val generate :
  ctx:Types.generation_context ->
  output_mode:Layer1_helpers.output_mode ->
  ?manifest:string ->
  Types.gir_record ->
  Buffer.t ->
  unit
(** [manifest] is the type that [t] is equal to: the layer 1 type, in a layer 2
    interface. *)

val missing_field_note :
  ctx:Types.generation_context -> Value_record.field -> string option
(** What the doc of a field newer than its record says about older libraries. *)

val make_signature : Value_record.field list -> Buffer.t -> unit
(** The [val] of a function from the fields to a record. *)

val make_parameters : Value_record.field list -> string
(** The parameters of its definition, with their defaults. *)
