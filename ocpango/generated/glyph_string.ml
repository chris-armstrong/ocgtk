(* GENERATED CODE - DO NOT EDIT *)

include Raw.Glyph_string

let extents_range self start end_ (font : Font.font_t) =
  Raw.Glyph_string.extents_range self start end_ font#as_font

let extents self (font : Font.font_t) =
  Raw.Glyph_string.extents self font#as_font
