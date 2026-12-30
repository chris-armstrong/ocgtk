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
