(* GENERATED CODE - DO NOT EDIT *)
(* DBusErrorEntry: DBusErrorEntry *)

(** Struct used in [Gio.DBusError.register_error_domain].

    Layer 2 code can use {!Ocgio.D_bus_error_entry}, with the same [t]. *)

type t = { error_code : int; dbus_error_name : string }

let make ~error_code ~dbus_error_name = { error_code; dbus_error_name }

(* Methods *)
