(* GENERATED CODE - DO NOT EDIT *)
(* AttrInt: AttrInt *)

(** The [PangoAttrInt] structure is used to represent attributes with an integer
    or enumeration value.

    Layer 2 code can use {!Ocpango.Attr_int}, with the same [t]. *)

type t = { value : int  (** the value of the attribute *) }

val make : value:int -> t
(** A record with these fields. *)

(* Methods *)
