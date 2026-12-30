(* GENERATED CODE - DO NOT EDIT *)
(* FileAttributeInfo: FileAttributeInfo *)

(** Information about a specific attribute.

    Layer 2 code can use {!Ocgio.File_attribute_info}, with the same [t]. *)

type t = {
  name : string;
  type_ : Ocgio_enums.fileattributetype;
  flags : Ocgio_enums.fileattributeinfoflags;
}

let make ~name ~type_ ~flags = { name; type_; flags }

(* Methods *)
