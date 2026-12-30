(* GENERATED CODE - DO NOT EDIT *)
(* GlyphInfo: GlyphInfo *)

(** A [PangoGlyphInfo] structure represents a single glyph with positioning
    information and visual attributes.

    Layer 2 code can use {!Ocpango.Glyph_info}, with the same [t]. *)

type t = {
  glyph : int;  (** the glyph itself. *)
  geometry : Glyph_geometry.t;
      (** the positional information about the glyph. *)
  attr : Glyph_vis_attr.t;  (** the visual attributes of the glyph. *)
}

val make : glyph:int -> geometry:Glyph_geometry.t -> attr:Glyph_vis_attr.t -> t
(** A record with these fields. *)

(* Methods *)
