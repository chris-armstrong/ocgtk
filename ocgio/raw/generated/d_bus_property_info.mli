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
