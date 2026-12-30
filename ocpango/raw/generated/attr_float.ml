(* GENERATED CODE - DO NOT EDIT *)
(* AttrFloat: AttrFloat *)

(** The [PangoAttrFloat] structure is used to represent attributes with a float
    or double value.

    Layer 2 code can use {!Ocpango.Attr_float}, with the same [t]. *)

type t = { value : float }

let make ~value = { value }

(* Methods *)
