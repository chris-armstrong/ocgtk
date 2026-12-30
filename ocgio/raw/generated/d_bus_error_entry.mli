(* GENERATED CODE - DO NOT EDIT *)
(* DBusErrorEntry: DBusErrorEntry *)

(** Struct used in [Gio.DBusError.register_error_domain].

    Layer 2 code can use {!Ocgio.D_bus_error_entry}, with the same [t]. *)

type t = {
  error_code : int;  (** an error code *)
  dbus_error_name : string;
      (** the D-Bus error name to associate with [error_code] *)
}

val make : error_code:int -> dbus_error_name:string -> t
(** A record with these fields. *)

(* Methods *)
