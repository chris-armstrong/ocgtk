(* GENERATED CODE - DO NOT EDIT *)
(* AttrClass: AttrClass *)

(** The [PangoAttrClass] structure stores the type and operations for a
    particular type of attribute.

    The functions in this structure should not be called directly. Instead, one
    should use the wrapper functions provided for [PangoAttribute].

    Layer 2 code can use {!Ocpango.Attr_class}, with the same [t]. *)

type t = [ `pango_attr_class ] Gobject.record

(* Methods *)
