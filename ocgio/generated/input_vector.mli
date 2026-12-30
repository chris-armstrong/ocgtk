(* GENERATED CODE - DO NOT EDIT *)

(** Structure used for scatter/gather data input. You generally pass in an array
    of [GInputVectors] and the operation will store the read data starting in
    the first buffer, switching to the next as needed.

    The same type and functions as {!Ocgio.Raw.Input_vector}. *)

include module type of struct
  include Raw.Input_vector
end
