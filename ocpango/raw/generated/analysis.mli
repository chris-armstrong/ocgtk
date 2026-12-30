(* GENERATED CODE - DO NOT EDIT *)
(* Analysis: Analysis *)

(** The [PangoAnalysis] structure stores information about the properties of a
    segment of text.

    Layer 2 code can use {!Ocpango.Analysis}, with the same [t]. *)

type t = {
  font : Context_and__font_and__font_map_and__fontset.Font.t option;
      (** the font for this segment. *)
  level : UInt8.t;  (** the bidirectional level for this segment. *)
  gravity : UInt8.t;
      (** the glyph orientation for this segment (A [PangoGravity]). *)
  flags : UInt8.t;
      (** boolean flags for this segment (Since: 1.16).

          Needs Pango 1.16. With an older library it reads as
          [(UInt8.of_int 0)], and a value you set is ignored. *)
  script : UInt8.t;
      (** the detected script for this segment (A [PangoScript]) (Since: 1.18).

          Needs Pango 1.18. With an older library it reads as
          [(UInt8.of_int 0)], and a value you set is ignored. *)
  language : Language.t option;  (** the detected language for this segment. *)
}

val make :
  ?font:Context_and__font_and__font_map_and__fontset.Font.t ->
  level:UInt8.t ->
  gravity:UInt8.t ->
  ?flags:UInt8.t ->
  ?script:UInt8.t ->
  ?language:Language.t ->
  unit ->
  t
(** A record with these fields. *)

(* Methods *)
