(* GENERATED CODE - DO NOT EDIT *)

(** The [PangoRectangle] structure represents a rectangle.

    [PangoRectangle] is frequently used to represent the logical or ink extents
    of a single glyph or section of text. (See, for instance,
    [Pango.Font.get_glyph_extents].)

    The same type and functions as {!Ocpango.Raw.Rectangle}. *)

include module type of struct
  include Raw.Rectangle
end
