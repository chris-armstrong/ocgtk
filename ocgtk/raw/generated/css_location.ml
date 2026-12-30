(* GENERATED CODE - DO NOT EDIT *)
(* CssLocation: CssLocation *)

(** Points at a location inside a CSS stream.

    Layer 2 code can use {!Ocgtk.Css_location}, with the same [t]. *)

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
