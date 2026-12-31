(* GENERATED CODE - DO NOT EDIT *)
(* DBusNodeInfo: DBusNodeInfo *)

(** Information about nodes in a remote object hierarchy.

    Layer 2 code can use {!Ocgio.D_bus_node_info}, with the same [t]. *)

type t = [ `gio_d_bus_node_info ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gio_d_bus_node_info_get_type"

external new_for_xml : string -> (t, GError.t) result
  = "ml_g_dbus_node_info_new_for_xml"
(** Parses [xml_data] and returns a
    {{!Ocgio.Raw.D_bus_node_info}[GDBusNodeInfo]} representing the data.

    The introspection XML must contain exactly one top-level [<node>] element.

    Note that this routine is using a GMarkup-based parser that only accepts a
    subset of valid XML documents. *)

(* Methods *)

external ref : t -> t = "ml_g_dbus_node_info_ref"
(** If [info] is statically allocated does nothing. Otherwise increases the
    reference count. *)

external lookup_interface : t -> string -> D_bus_interface_info.t option
  = "ml_g_dbus_node_info_lookup_interface"
(** Looks up information about an interface.

    The cost of this function is O(n) in number of interfaces. *)

(* Fields *)

external path : t -> string option = "ml_gio_d_bus_node_info_field_get_path"
(** The path of the node or [None] if omitted. Note that this may be a relative
    path. See the D-Bus specification for more details. *)

external interfaces : t -> D_bus_interface_info.t array
  = "ml_gio_d_bus_node_info_field_get_interfaces"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_interface_info}[GDBusInterfaceInfo]} structures or [None]
    if there are no interfaces.

    The array is empty when C has [NULL]. *)

external nodes : t -> t array = "ml_gio_d_bus_node_info_field_get_nodes"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_node_info}[GDBusNodeInfo]} structures or [None] if there
    are no nodes.

    The array is empty when C has [NULL]. *)

external annotations : t -> D_bus_annotation_info.t array
  = "ml_gio_d_bus_node_info_field_get_annotations"
(** A pointer to a null-terminated array of pointers to
    {{!Ocgio.Raw.D_bus_annotation_info}[GDBusAnnotationInfo]} structures or
    [None] if there are no annotations.

    The array is empty when C has [NULL]. *)
