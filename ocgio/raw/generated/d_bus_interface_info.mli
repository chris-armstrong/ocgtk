(* GENERATED CODE - DO NOT EDIT *)
(* DBusInterfaceInfo: DBusInterfaceInfo *)

(** Information about a D-Bus interface.

    Layer 2 code can use {!Ocgio.D_bus_interface_info}, with the same [t]. *)

type t = [ `gio_d_bus_interface_info ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gio_d_bus_interface_info_get_type"

(* Methods *)

external ref : t -> t = "ml_g_dbus_interface_info_ref"
(** If [info] is statically allocated does nothing. Otherwise increases the
    reference count. *)

external lookup_signal : t -> string -> D_bus_signal_info.t option
  = "ml_g_dbus_interface_info_lookup_signal"
(** Looks up information about a signal.

    The cost of this function is O(n) in number of signals unless
    {{!Ocgio.Raw.D_bus_interface_info.val-cache_build}[g_dbus_interface_info_cache_build
                                                       ()]} has been used on
    [info]. *)

external lookup_property : t -> string -> D_bus_property_info.t option
  = "ml_g_dbus_interface_info_lookup_property"
(** Looks up information about a property.

    The cost of this function is O(n) in number of properties unless
    {{!Ocgio.Raw.D_bus_interface_info.val-cache_build}[g_dbus_interface_info_cache_build
                                                       ()]} has been used on
    [info]. *)

external lookup_method : t -> string -> D_bus_method_info.t option
  = "ml_g_dbus_interface_info_lookup_method"
(** Looks up information about a method.

    The cost of this function is O(n) in number of methods unless
    {{!Ocgio.Raw.D_bus_interface_info.val-cache_build}[g_dbus_interface_info_cache_build
                                                       ()]} has been used on
    [info]. *)

external cache_release : t -> unit = "ml_g_dbus_interface_info_cache_release"
(** Decrements the usage count for the cache for [info] built by
    {{!Ocgio.Raw.D_bus_interface_info.val-cache_build}[g_dbus_interface_info_cache_build
                                                       ()]} (if any) and frees
    the resources used by the cache if the usage count drops to zero. *)

external cache_build : t -> unit = "ml_g_dbus_interface_info_cache_build"
(** Builds a lookup-cache to speed up
    {{!Ocgio.Raw.D_bus_interface_info.val-lookup_method}[g_dbus_interface_info_lookup_method
                                                         ()]},
    {{!Ocgio.Raw.D_bus_interface_info.val-lookup_signal}[g_dbus_interface_info_lookup_signal
                                                         ()]} and
    {{!Ocgio.Raw.D_bus_interface_info.val-lookup_property}[g_dbus_interface_info_lookup_property
                                                           ()]}.

    If this has already been called with [info], the existing cache is used and
    its use count is increased.

    Note that [info] cannot be modified until
    {{!Ocgio.Raw.D_bus_interface_info.val-cache_release}[g_dbus_interface_info_cache_release
                                                         ()]} is called. *)

(* Fields *)

external name : t -> string = "ml_gio_d_bus_interface_info_field_get_name"
[@@ocaml.doc
  "The name of the D-Bus interface, e.g. \"org.freedesktop.DBus.Properties\"."]

external methods : t -> D_bus_method_info.t array
  = "ml_gio_d_bus_interface_info_field_get_methods"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_method_info}[GDBusMethodInfo]} structures or [None] if
    there are no methods.

    The array is empty when C has [NULL]. *)

external signals : t -> D_bus_signal_info.t array
  = "ml_gio_d_bus_interface_info_field_get_signals"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_signal_info}[GDBusSignalInfo]} structures or [None] if
    there are no signals.

    The array is empty when C has [NULL]. *)

external properties : t -> D_bus_property_info.t array
  = "ml_gio_d_bus_interface_info_field_get_properties"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_property_info}[GDBusPropertyInfo]} structures or [None]
    if there are no properties.

    The array is empty when C has [NULL]. *)

external annotations : t -> D_bus_annotation_info.t array
  = "ml_gio_d_bus_interface_info_field_get_annotations"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_annotation_info}[GDBusAnnotationInfo]} structures or
    [None] if there are no annotations.

    The array is empty when C has [NULL]. *)
