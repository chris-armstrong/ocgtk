(** The lengths that a C function expects of its array and string parameters.

    The C function reads as many elements as it is told there are, so a stub
    passes the length of the OCaml array or string. A function that takes an
    array of a fixed size is told nothing, so the stub checks the length. *)

type t

val of_parameters : Types.gir_param list -> t
(** Finds the arrays with a length parameter or a fixed size, and the strings
    with a length parameter, among the parameters of a method or a constructor,
    without the instance. *)

val expression : t -> param_index:int -> string option
(** What to pass for the parameter at [param_index], if it is the length of an
    array or a string. The length of an array is a variable that the array's
    conversion declares. *)

val checks : c_identifier:string -> t -> string list
(** C statements that raise [Invalid_argument] when an array does not have its
    fixed size, or when arrays that share a length parameter differ in length.
    They must run before anything is allocated.
    @raise Failure if an array that shares its length parameter is nullable. *)
