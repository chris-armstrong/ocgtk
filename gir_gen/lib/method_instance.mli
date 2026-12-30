(** What a method does with the record it is called on, and the function that
    follows from it.

    An OCaml record made of a struct's fields can't be changed in place, so the
    C functions that do return the new value instead. See
    {!Types.instance_role}. *)

val set_roles :
  ctx:Types.generation_context -> Types.gir_record -> Types.gir_record
(** Works out [instance_role] for each of the record's methods. Also drops the
    [alloc] constructor of a record that has initialisers: all it can give is a
    record with nothing in it. *)

val is_filled : Types.gir_method -> bool
(** The function takes no record. *)

val is_optional : Types.gir_method -> bool
(** The function returns [None] when the C function returns [FALSE]. *)

val c_param_names : Types.gir_method -> string list
(** The names of the parameters of the method's C stub, never empty: [self],
    unless the function makes the record, then the in-parameters. *)
