(* GENERATED CODE - DO NOT EDIT *)
(* AttrString: AttrString *)

(** The [PangoAttrString] structure is used to represent attributes with a
    string value.

    Layer 2 code can use {!Ocpango.Attr_string}, with the same [t]. *)

type t = {
  value : string;  (** the string which is the value of the attribute *)
}

val make : value:string -> t
(** A record with these fields. *)

(* Methods *)
