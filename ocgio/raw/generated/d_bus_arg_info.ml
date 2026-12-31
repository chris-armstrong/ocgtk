(* GENERATED CODE - DO NOT EDIT *)
(* DBusArgInfo: DBusArgInfo *)

(** Information about an argument for a method or a signal.

    Layer 2 code can use {!Ocgio.D_bus_arg_info}, with the same [t]. *)

type t = [ `gio_d_bus_arg_info ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gio_d_bus_arg_info_get_type"

(* Methods *)

external ref : t -> t = "ml_g_dbus_arg_info_ref"
(** If [info] is statically allocated does nothing. Otherwise increases the
    reference count. *)

(* Fields *)

external name : t -> string option = "ml_gio_d_bus_arg_info_field_get_name"
(** Name of the argument, e.g. [unix_user_id]. *)

external signature : t -> string = "ml_gio_d_bus_arg_info_field_get_signature"
(** D-Bus signature of the argument (a single complete type). *)

external annotations : t -> D_bus_annotation_info.t array
  = "ml_gio_d_bus_arg_info_field_get_annotations"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_annotation_info}[GDBusAnnotationInfo]} structures or
    [None] if there are no annotations.

    The array is empty when C has [NULL]. *)
