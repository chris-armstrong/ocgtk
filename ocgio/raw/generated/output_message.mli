(* GENERATED CODE - DO NOT EDIT *)
(* OutputMessage: OutputMessage *)

(** Structure used for scatter/gather data output when sending multiple messages
    or packets in one go. You generally pass in an array of [GOutputVectors] and
    the operation will use all the buffers as if they were one buffer.

    If [address] is [None] then the message is sent to the default receiver (as
    previously set by {{!Ocgio.Raw.Socket.val-connect}[g_socket_connect ()]}).

    Layer 2 code can use {!Ocgio.Output_message}, with the same [t]. *)

type t = [ `gio_output_message ] Gobject.record

(* Methods *)
