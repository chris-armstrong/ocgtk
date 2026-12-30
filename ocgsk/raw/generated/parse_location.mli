(* GENERATED CODE - DO NOT EDIT *)
(* ParseLocation: ParseLocation *)

(** A location in a parse buffer.

    Layer 2 code can use {!Ocgsk.Parse_location}, with the same [t]. *)

type t = {
  bytes : Gsize.t;
      (** the offset of the location in the parse buffer, as bytes *)
  chars : Gsize.t;
      (** the offset of the location in the parse buffer, as characters *)
  lines : Gsize.t;  (** the line of the location in the parse buffer *)
  line_bytes : Gsize.t;  (** the position in the line, as bytes *)
  line_chars : Gsize.t;  (** the position in the line, as characters *)
}

val make :
  bytes:Gsize.t ->
  chars:Gsize.t ->
  lines:Gsize.t ->
  line_bytes:Gsize.t ->
  line_chars:Gsize.t ->
  t
(** A record with these fields. *)

(* Methods *)
