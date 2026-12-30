(* GENERATED CODE - DO NOT EDIT *)
(* AttrFontFeatures: AttrFontFeatures *)

(** The [PangoAttrFontFeatures] structure is used to represent OpenType font
    features as an attribute.

    Layer 2 code can use {!Ocpango.Attr_font_features}, with the same [t]. *)

type t = { features : string }

let make ~features = { features }

(* Methods *)
