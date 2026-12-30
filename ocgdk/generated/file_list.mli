(* GENERATED CODE - DO NOT EDIT *)

(** An opaque type representing a list of files.

    The same type and functions as {!Ocgdk.Raw.File_list}, except that objects
    are passed and returned as layer 2 objects. *)

type t = Raw.File_list.t

external gtype : unit -> Gobject.Type.t = "ml_gdk_file_list_get_type"

val new_from_array : Ocgio.File.file_t array -> Gsize.t -> t
(** Creates a new [GdkFileList] for the given array of files.

    This function is meant to be used by language bindings. *)

val new_from_list : Ocgio.File.file_t list -> t
(** Creates a new files list container from a singly linked list of [GFile]
    instances.

    This function is meant to be used by language bindings *)

val get_files : t -> Ocgio.File.file_t list
(** Retrieves the list of files inside a [GdkFileList].

    This function is meant for language bindings. *)
