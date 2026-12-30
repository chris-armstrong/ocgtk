(* GENERATED CODE - DO NOT EDIT *)
(* ParseLocation: ParseLocation *)

(** A location in a parse buffer.

    Layer 2 code can use {!Ocgsk.Parse_location}, with the same [t]. *)

type t = {
  bytes : Gsize.t;
  chars : Gsize.t;
  lines : Gsize.t;
  line_bytes : Gsize.t;
  line_chars : Gsize.t;
}

let make ~bytes ~chars ~lines ~line_bytes ~line_chars =
  { bytes; chars; lines; line_bytes; line_chars }

(* Methods *)
