(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoGlyphItem] is a pair of a [PangoItem] and the glyphs resulting from
    shaping the items text.

    As an example of the usage of [PangoGlyphItem], the results of shaping text
    with [PangoLayout] is a list of [PangoLayoutLine], each of which contains a
    list of [PangoGlyphItem].

    The same type and functions as {!Ocpango.Raw.Glyph_item}. *)

include module type of struct
  include Raw.Glyph_item
end
