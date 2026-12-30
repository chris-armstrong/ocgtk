(* GENERATED CODE - DO NOT EDIT *)
(* Rectangle: Rectangle *)

(** The [PangoRectangle] structure represents a rectangle.

    [PangoRectangle] is frequently used to represent the logical or ink extents
    of a single glyph or section of text. (See, for instance,
    {{!Ocpango.Raw.Font.val-get_glyph_extents}[Pango.Font.get_glyph_extents]}.)

    Layer 2 code can use {!Ocpango.Rectangle}, with the same [t]. *)

type t = {
  x : int;  (** X coordinate of the left side of the rectangle. *)
  y : int;  (** Y coordinate of the the top side of the rectangle. *)
  width : int;  (** width of the rectangle. *)
  height : int;  (** height of the rectangle. *)
}

val make : x:int -> y:int -> width:int -> height:int -> t
(** A record with these fields. *)

(* Methods *)
