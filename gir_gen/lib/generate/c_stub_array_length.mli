(** Parameters that hold the length of an array parameter.

    The C function reads as many elements as it is told there are, so a stub
    passes the length of the OCaml array and ignores the caller's own count. *)

type t

val of_parameters : Types.gir_param list -> t
(** Finds the length parameters among the parameters of a method or a
    constructor, without the instance. *)

val variable : t -> param_index:int -> string option
(** The C variable to pass for the parameter at [param_index], if it is the
    length of an array. The array's conversion declares the variable. *)

val checks : c_identifier:string -> t -> string list
(** C statements that raise [Invalid_argument] when arrays that share a length
    parameter differ in length. They must run before anything is allocated.
    @raise Failure if one of those arrays is nullable. *)
