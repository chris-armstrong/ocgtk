(* GENERATED CODE - DO NOT EDIT *)
(* FileAttributeInfo: FileAttributeInfo *)

(** Information about a specific attribute.

    Layer 2 code can use {!Ocgio.File_attribute_info}, with the same [t]. *)

type t = {
  name : string;  (** the name of the attribute. *)
  type_ : Ocgio_enums.fileattributetype;
      (** the {{!Ocgio.Enums.type-fileattributetype}[GFileAttributeType]} type
          of the attribute. *)
  flags : Ocgio_enums.fileattributeinfoflags;
      (** a set of
          {{!Ocgio.Enums.type-fileattributeinfoflags}[GFileAttributeInfoFlags]}.
      *)
}

val make :
  name:string ->
  type_:Ocgio_enums.fileattributetype ->
  flags:Ocgio_enums.fileattributeinfoflags ->
  t
(** A record with these fields. *)

(* Methods *)
