(* GENERATED CODE - DO NOT EDIT *)
(* AttrShape: AttrShape *)

(** The [PangoAttrShape] structure is used to represent attributes which impose
    shape restrictions.

    Layer 2 code can use {!Ocpango.Attr_shape}, with the same [t]. *)

type t = { ink_rect : Rectangle.t; logical_rect : Rectangle.t }

let make ~ink_rect ~logical_rect = { ink_rect; logical_rect }

(* Methods *)
