(* GENERATED CODE - DO NOT EDIT *)
(* AccessibleTextRange: AccessibleTextRange *)

(** A range inside the text of an accessible object.

    Layer 2 code can use {!Ocgtk.Accessible_text_range}, with the same [t]. *)

type t = {
  start : Gsize.t;  (** the start of the range, in characters *)
  length : Gsize.t;  (** the length of the range, in characters *)
}

val make : start:Gsize.t -> length:Gsize.t -> t
(** A record with these fields. *)

(* Methods *)
