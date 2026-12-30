(* GENERATED CODE - DO NOT EDIT *)
(* AttrFontDesc: AttrFontDesc *)

(** The [PangoAttrFontDesc] structure is used to store an attribute that sets
    all aspects of the font description at once.

    Layer 2 code can use {!Ocpango.Attr_font_desc}, with the same [t]. *)

type t = { desc : Font_description.t }

let make ~desc = { desc }

(* Methods *)
