(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoGlyphString] is used to store strings of glyphs with geometry and
    visual attribute information.

    The storage for the glyph information is owned by the structure which
    simplifies memory management.

    The same type and functions as {!Ocpango.Raw.Glyph_string}, except that
    objects are passed and returned as layer 2 objects. *)

type t = Raw.Glyph_string.t

external gtype : unit -> Gobject.Type.t = "ml_pango_glyph_string_get_type"

external new_ : unit -> t = "ml_pango_glyph_string_new"
(** Create a new [PangoGlyphString]. *)

external x_to_index : t -> string -> Raw.Analysis.t -> int -> int * int
  = "ml_pango_glyph_string_x_to_index"
(** Convert from x offset to character position.

    Character positions are computed by dividing up each cluster into equal
    portions. In scripts where positioning within a cluster is not allowed (such
    as Thai), the returned value may not be a valid cursor position; the caller
    must combine the result with the logical attributes for the text to compute
    the valid cursor position. *)

external set_size : t -> int -> unit = "ml_pango_glyph_string_set_size"
(** Resize a glyph string to the given length. *)

external index_to_x_full :
  t -> string -> Raw.Analysis.t -> Raw.Log_attr.t option -> int -> bool -> int
  = "ml_pango_glyph_string_index_to_x_full_bytecode"
    "ml_pango_glyph_string_index_to_x_full_native"
(** Converts from character position to x position.

    This variant of
    {{!Ocpango.Glyph_string.val-index_to_x}[Pango.GlyphString.index_to_x]}
    additionally accepts a [PangoLogAttr] array. The grapheme boundary
    information in it can be used to disambiguate positioning inside some
    complex clusters. *)

external index_to_x : t -> string -> Raw.Analysis.t -> int -> bool -> int
  = "ml_pango_glyph_string_index_to_x"
(** Converts from character position to x position.

    The X position is measured from the left edge of the run. Character
    positions are obtained using font metrics for ligatures where available, and
    computed by dividing up each cluster into equal portions, otherwise.

    Glyph positions *)

external get_width : t -> int = "ml_pango_glyph_string_get_width"
(** Computes the logical width of the glyph string.

    This can also be computed using
    {{!Ocpango.Glyph_string.val-extents}[Pango.GlyphString.extents]}. However,
    since this only computes the width, it's much faster. This is in fact only a
    convenience function that computes the sum of \@geometry.width for each
    glyph in the [glyphs]. *)

val extents_range :
  t -> int -> int -> Font.font_t -> Raw.Rectangle.t * Raw.Rectangle.t
(** Computes the extents of a sub-portion of a glyph string.

    The extents are relative to the start of the glyph string range (the origin
    of their coordinate system is at the start of the range, not at the start of
    the entire glyph string). *)

val extents : t -> Font.font_t -> Raw.Rectangle.t * Raw.Rectangle.t
(** Compute the logical and ink extents of a glyph string.

    See the documentation for [Pango.Font.get_glyph_extents] for details about
    the interpretation of the rectangles.

    Examples of logical (red) and ink (green) rects: *)

external glyphs : t -> Raw.Glyph_info.t array
  = "ml_pango_glyph_string_field_get_glyphs"
(** array of glyph information

    The array is empty when C has [NULL]. *)

external log_clusters : t -> int array
  = "ml_pango_glyph_string_field_get_log_clusters"
(** logical cluster info, indexed by the byte index within the text
    corresponding to the glyph string

    The array is empty when C has [NULL]. *)

external set_glyphs : t -> Raw.Glyph_info.t array -> unit
  = "ml_pango_glyph_string_field_set_glyphs"
(** Sets [glyphs], in this copy of the record only.

    @raise Invalid_argument
      if the array's length differs from the current one, or if a number in it
      is out of range. The elements before that one are set. *)

val update : ?glyphs:Raw.Glyph_info.t array -> t -> unit
(** Sets the fields that are given. *)

external copy : t -> t = "ml_pango_glyph_string_field_copy"
(** A new record with the same contents. Changing it doesn't change the
    original. *)
