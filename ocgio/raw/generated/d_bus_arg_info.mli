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
