(* GENERATED CODE - DO NOT EDIT *)
(* Attribute: Attribute *)

(** The [PangoAttribute] structure represents the common portions of all
    attributes.

    Particular types of attributes include this structure as their initial
    portion. The common portion of the attribute holds the range to which the
    value in the type-specific part of the attribute applies and should be
    initialized using {{!Ocpango.Raw.Attribute.val-init}[Pango.Attribute.init]}.
    By default, an attribute will have an all-inclusive range of
    \[0,[G_MAXUINT]\].

    Layer 2 code can use {!Ocpango.Attribute}, with the same [t]. *)

type t = [ `pango_attribute ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_pango_attribute_get_type"

(* Methods *)

external init : t -> Attr_class.t -> unit = "ml_pango_attribute_init"
(** Initializes [attr]'s klass to [klass], it's start_index to
    {{!Ocpango.Constants.attr_index_from_text_beginning}[PANGO_ATTR_INDEX_FROM_TEXT_BEGINNING]}
    and end_index to
    {{!Ocpango.Constants.attr_index_to_text_end}[PANGO_ATTR_INDEX_TO_TEXT_END]}
    such that the attribute applies to the entire text by default. *)

external equal : t -> t -> bool = "ml_pango_attribute_equal"
(** Compare two attributes for equality.

    This compares only the actual value of the two attributes and not the ranges
    that the attributes apply to. *)
