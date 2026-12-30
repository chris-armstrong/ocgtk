(* GENERATED CODE - DO NOT EDIT *)
(* AttrLanguage: AttrLanguage *)

(** The [PangoAttrLanguage] structure is used to represent attributes that are
    languages.

    Layer 2 code can use {!Ocpango.Attr_language}, with the same [t]. *)

type t = { value : Language.t option }

let make ?value () = { value }

(* Methods *)
