(** Parameters that only say how long an array or a string is, going by the
    [length] attribute of GIR arrays, and by the override file for strings.

    OCaml arrays and strings know their length, so these parameters are left out
    of the generated signatures. A stub gives C the length of the one it was
    passed, and uses the length it gets from C to build the array it returns. *)

val is_length :
  ?return_type:Types.gir_type -> Types.gir_param list -> param_index:int -> bool
(** Whether the parameter at [param_index] is the length of a string that goes
    into the function, or of an array that goes the same way: into the function,
    or out of it as a parameter or as the result. *)

val method_parameters : Types.gir_method -> Types.gir_param list
(** The parameters that are not lengths. *)

val constructor_parameters : Types.gir_constructor -> Types.gir_param list
(** The parameters that are not lengths. *)
