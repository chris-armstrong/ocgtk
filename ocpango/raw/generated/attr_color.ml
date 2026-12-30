(* GENERATED CODE - DO NOT EDIT *)
(* AttrColor: AttrColor *)

(** The [PangoAttrColor] structure is used to represent attributes that are
    colors.

    Layer 2 code can use {!Ocpango.Attr_color}, with the same [t]. *)

type t = { color : Color.t }

let make ~color = { color }

(* Methods *)
