(* GENERATED CODE - DO NOT EDIT *)
(* GlyphInfo: GlyphInfo *)

(** A [PangoGlyphInfo] structure represents a single glyph with positioning
    information and visual attributes.

    Layer 2 code can use {!Ocpango.Glyph_info}, with the same [t]. *)

type t = { glyph : int; geometry : Glyph_geometry.t; attr : Glyph_vis_attr.t }

let make ~glyph ~geometry ~attr = { glyph; geometry; attr }

(* Methods *)
