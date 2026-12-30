(** The C code for the elements of an OCaml array, which holds floats unboxed
    and anything else as a [value] each. The element index is always [i]. *)

val is_float : Types.type_mapping -> bool
(** Whether an array of this type holds its elements unboxed. *)

val get : is_float:bool -> convert:(string -> string) -> string -> string
(** [get ~is_float ~convert array] is the C value of an element. [convert] is
    given an element that is a [value]. *)

val alloc : is_float:bool -> string -> string
(** [alloc ~is_float length] is a new array. *)

val store : is_float:bool -> string -> string -> string
(** [store ~is_float array item] is the statement that sets an element. [item]
    is a C [double] when [is_float], and otherwise a [value]. *)
