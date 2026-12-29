(* GENERATED CODE - DO NOT EDIT *)

(** Structure used for scatter/gather data output. You generally pass in an
    array of [GOutputVectors] and the operation will use all the buffers as if
    they were one buffer.

    The same type and functions as {!Ocgio.Raw.Output_vector}. *)

include module type of struct
  include Raw.Output_vector
end
