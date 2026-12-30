(* GENERATED CODE - DO NOT EDIT *)
(* AccessibleTextRange: AccessibleTextRange *)

(** A range inside the text of an accessible object.

    Layer 2 code can use {!Ocgtk.Accessible_text_range}, with the same [t]. *)

type t = { start : Gsize.t; length : Gsize.t }

let make ~start ~length = { start; length }

(* Methods *)
