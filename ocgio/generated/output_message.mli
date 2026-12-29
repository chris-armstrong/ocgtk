(* GENERATED CODE - DO NOT EDIT *)

(** Structure used for scatter/gather data output when sending multiple messages
    or packets in one go. You generally pass in an array of [GOutputVectors] and
    the operation will use all the buffers as if they were one buffer.

    If [address] is [None] then the message is sent to the default receiver (as
    previously set by
    {{!Ocgio.Socket.class-type-socket_t.method-connect}[g_socket_connect ()]}).

    The same type and functions as {!Ocgio.Raw.Output_message}. *)

include module type of struct
  include Raw.Output_message
end
