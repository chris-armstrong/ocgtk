(* GENERATED CODE - DO NOT EDIT *)
(* DBusSignalInfo: DBusSignalInfo *)

(** Information about a signal on a D-Bus interface.

    Layer 2 code can use {!Ocgio.D_bus_signal_info}, with the same [t]. *)

type t = [ `gio_d_bus_signal_info ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gio_d_bus_signal_info_get_type"

(* Methods *)

external ref : t -> t = "ml_g_dbus_signal_info_ref"
(** If [info] is statically allocated does nothing. Otherwise increases the
    reference count. *)

(* Fields *)

external name : t -> string = "ml_gio_d_bus_signal_info_field_get_name"
[@@ocaml.doc "The name of the D-Bus signal, e.g. \"NameOwnerChanged\"."]

external args : t -> D_bus_arg_info.t array
  = "ml_gio_d_bus_signal_info_field_get_args"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_arg_info}[GDBusArgInfo]} structures or [None] if there
    are no arguments.

    The array is empty when C has [NULL]. *)

external annotations : t -> D_bus_annotation_info.t array
  = "ml_gio_d_bus_signal_info_field_get_annotations"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_annotation_info}[GDBusAnnotationInfo]} structures or
    [None] if there are no annotations.

    The array is empty when C has [NULL]. *)
