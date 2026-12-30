(* GENERATED CODE - DO NOT EDIT *)
(* Rectangle: Rectangle *)

(** The [PangoRectangle] structure represents a rectangle.

    [PangoRectangle] is frequently used to represent the logical or ink extents
    of a single glyph or section of text. (See, for instance,
    {{!Ocpango.Raw.Font.val-get_glyph_extents}[Pango.Font.get_glyph_extents]}.)

    Layer 2 code can use {!Ocpango.Rectangle}, with the same [t]. *)

type t = { x : int; y : int; width : int; height : int }

let make ~x ~y ~width ~height = { x; y; width; height }

(* Methods *)
