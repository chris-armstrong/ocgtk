(* GENERATED CODE - DO NOT EDIT *)
(* AttrSize: AttrSize *)

(** The [PangoAttrSize] structure is used to represent attributes which set font
    size.

    Layer 2 code can use {!Ocpango.Attr_size}, with the same [t]. *)

type t = {
  size : int;
      (** size of font, in units of 1/{{!Ocpango.Constants.scale}[PANGO_SCALE]}
          of a point (for
          {{!Ocpango.Enums.type-attrtype.constructor-SIZE}[PANGO_ATTR_SIZE]}) or
          of a device unit (for
          {{!Ocpango.Enums.type-attrtype.constructor-ABSOLUTE_SIZE}[PANGO_ATTR_ABSOLUTE_SIZE]})
      *)
  absolute : bool;
      (** whether the font size is in device units or points. This field is only
          present for compatibility with Pango-1.8.0
          ({{!Ocpango.Enums.type-attrtype.constructor-ABSOLUTE_SIZE}[PANGO_ATTR_ABSOLUTE_SIZE]}
          was added in 1.8.1); and always will be [false] for
          {{!Ocpango.Enums.type-attrtype.constructor-SIZE}[PANGO_ATTR_SIZE]} and
          [true] for
          {{!Ocpango.Enums.type-attrtype.constructor-ABSOLUTE_SIZE}[PANGO_ATTR_ABSOLUTE_SIZE]}.
      *)
}

val make : size:int -> absolute:bool -> t
(** A record with these fields. *)

(* Methods *)
