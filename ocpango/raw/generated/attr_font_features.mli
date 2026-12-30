(* GENERATED CODE - DO NOT EDIT *)
(* AttrFontFeatures: AttrFontFeatures *)

(** The [PangoAttrFontFeatures] structure is used to represent OpenType font
    features as an attribute.

    Layer 2 code can use {!Ocpango.Attr_font_features}, with the same [t]. *)

type t = { features : string  (** the features, as a string in CSS syntax *) }

val make : features:string -> t
(** A record with these fields. *)

(* Methods *)
