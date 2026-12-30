(* GENERATED CODE - DO NOT EDIT *)
(* OutputVector: OutputVector *)

(** Structure used for scatter/gather data output. You generally pass in an
    array of [GOutputVectors] and the operation will use all the buffers as if
    they were one buffer.

    Layer 2 code can use {!Ocgio.Output_vector}, with the same [t]. *)

type t = [ `gio_output_vector ] Gobject.record

(* Methods *)
