(* GENERATED CODE - DO NOT EDIT *)
(* AttrShape: AttrShape *)

(** The [PangoAttrShape] structure is used to represent attributes which impose
    shape restrictions.

    Layer 2 code can use {!Ocpango.Attr_shape}, with the same [t]. *)

type t = {
  ink_rect : Rectangle.t;  (** the ink rectangle to restrict to *)
  logical_rect : Rectangle.t;  (** the logical rectangle to restrict to *)
}

val make : ink_rect:Rectangle.t -> logical_rect:Rectangle.t -> t
(** A record with these fields. *)

(* Methods *)
