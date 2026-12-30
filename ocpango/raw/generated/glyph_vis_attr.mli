(* GENERATED CODE - DO NOT EDIT *)
(* GlyphVisAttr: GlyphVisAttr *)

(** A [PangoGlyphVisAttr] structure communicates information between the shaping
    and rendering phases.

    Currently, it contains cluster start and color information. More attributes
    may be added in the future.

    Clusters are stored in visual order, within the cluster, glyphs are always
    ordered in logical order, since visual order is meaningless; that is, in
    Arabic text, accent glyphs follow the glyphs for the base character.

    Layer 2 code can use {!Ocpango.Glyph_vis_attr}, with the same [t]. *)

type t = {
  is_cluster_start : bool;
      (** set for the first logical glyph in each cluster. *)
  is_color : bool;
      (** set if the the font will render this glyph with color. Since 1.50

          Needs Pango 1.50. With an older library it reads as [false], and a
          value you set is ignored. *)
}

val make : is_cluster_start:bool -> ?is_color:bool -> unit -> t
(** A record with these fields. *)

(* Methods *)
