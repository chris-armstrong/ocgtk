(* GENERATED CODE - DO NOT EDIT *)
(* AttrString: AttrString *)

(** The [PangoAttrString] structure is used to represent attributes with a
    string value.

    Layer 2 code can use {!Ocpango.Attr_string}, with the same [t]. *)

type t = { value : string }

let make ~value = { value }

(* Methods *)
