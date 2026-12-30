(* GENERATED CODE - DO NOT EDIT *)
(* DBusPropertyInfo: DBusPropertyInfo *)

(** Information about a D-Bus property on a D-Bus interface.

    Layer 2 code can use {!Ocgio.D_bus_property_info}, with the same [t]. *)

type t = [ `gio_d_bus_property_info ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gio_d_bus_property_info_get_type"

(* Methods *)

external ref : t -> t = "ml_g_dbus_property_info_ref"
(** If [info] is statically allocated does nothing. Otherwise increases the
    reference count. *)

(* Fields *)

external name : t -> string = "ml_gio_d_bus_property_info_field_get_name"
[@@ocaml.doc "The name of the D-Bus property, e.g. \"SupportedFilesystems\"."]

external signature : t -> string
  = "ml_gio_d_bus_property_info_field_get_signature"
(** The D-Bus signature of the property (a single complete type). *)

external flags : t -> Ocgio_enums.dbuspropertyinfoflags
  = "ml_gio_d_bus_property_info_field_get_flags"
(** Access control flags for the property. *)

external annotations : t -> D_bus_annotation_info.t array
  = "ml_gio_d_bus_property_info_field_get_annotations"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_annotation_info}[GDBusAnnotationInfo]} structures or
    [None] if there are no annotations.

    The array is empty when C has [NULL]. *)
