(** Finds the parameters of a C function that only give the length of another
    parameter, or of the result.

    C needs these parameters, but OCaml arrays and strings know their length.
    The generators use {!filtered_method_parameters} and
    {!filtered_constructor_parameters} to write OCaml signatures without them,
    and {!is_length} to recognise one while they go through all the parameters
    that C takes.

    The length of an array comes from the [length] attribute in the GIR file.
    GIR has nothing like it for strings, so the length of a string comes from a
    [(parameter ... (length_of ...))] or [(characters_of ...)] override.

    A string length without an override stays in the OCaml signature. So does
    the length that a function returns along with a string, because no override
    covers that. *)

val is_length :
  ?return_type:Types.gir_type -> Types.gir_param list -> param_index:int -> bool
(** Whether the parameter at [param_index] gives the length of an array or a
    string.

    An array and its length have to go the same way: both into the function, or
    both out of it. The array that comes out can be a parameter or the result,
    [return_type]. A string can only go in. *)

val filtered_method_parameters : Types.gir_method -> Types.gir_param list
(** The parameters of a method, without the lengths. *)

val filtered_constructor_parameters :
  Types.gir_constructor -> Types.gir_param list
(** The parameters of a constructor, without the lengths. *)
