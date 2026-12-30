(* GENERATED CODE - DO NOT EDIT *)
(* AttrSize: AttrSize *)

(** The [PangoAttrSize] structure is used to represent attributes which set font
    size.

    Layer 2 code can use {!Ocpango.Attr_size}, with the same [t]. *)

type t = { size : int; absolute : bool }

let make ~size ~absolute = { size; absolute }

(* Methods *)
