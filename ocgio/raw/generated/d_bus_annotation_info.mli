(* GENERATED CODE - DO NOT EDIT *)
(* DBusAnnotationInfo: DBusAnnotationInfo *)

(** Information about an annotation.

    Layer 2 code can use {!Ocgio.D_bus_annotation_info}, with the same [t]. *)

type t = [ `gio_d_bus_annotation_info ] Gobject.record

external gtype : unit -> Gobject.Type.t
  = "ml_gio_d_bus_annotation_info_get_type"

(* Methods *)

external ref : t -> t = "ml_g_dbus_annotation_info_ref"
(** If [info] is statically allocated does nothing. Otherwise increases the
    reference count. *)

(* Fields *)

external key : t -> string = "ml_gio_d_bus_annotation_info_field_get_key"
[@@ocaml.doc
  "The name of the annotation, e.g. \"org.freedesktop.DBus.Deprecated\"."]

external value : t -> string = "ml_gio_d_bus_annotation_info_field_get_value"
(** The value of the annotation. *)

external annotations : t -> t array
  = "ml_gio_d_bus_annotation_info_field_get_annotations"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_annotation_info}[GDBusAnnotationInfo]} structures or
    [None] if there are no annotations.

    The array is empty when C has [NULL]. *)
