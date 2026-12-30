(* GENERATED CODE - DO NOT EDIT *)
(* AttrColor: AttrColor *)

(** The [PangoAttrColor] structure is used to represent attributes that are
    colors.

    Layer 2 code can use {!Ocpango.Attr_color}, with the same [t]. *)

type t = {
  color : Color.t;  (** the [PangoColor] which is the value of the attribute *)
}

val make : color:Color.t -> t
(** A record with these fields. *)

(* Methods *)
