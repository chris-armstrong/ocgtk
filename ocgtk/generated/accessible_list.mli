(* GENERATED CODE - DO NOT EDIT *)

(** Wraps a list of references to
    {{!Ocgtk.Accessible.class-type-accessible_t}[Gtk.Accessible]} objects.

    The same type and functions as {!Ocgtk.Raw.Accessible_list}, except that
    objects are passed and returned as layer 2 objects. *)

type t = Raw.Accessible_list.t

external gtype : unit -> Gobject.Type.t = "ml_gtk_accessible_list_get_type"

val new_from_array : Accessible.accessible_t array -> Gsize.t -> t
(** Allocates a new list of accessible objects. *)

val new_from_list : Accessible.accessible_t list -> t
(** Allocates a new [GtkAccessibleList], doing a shallow copy of the passed list
    of accessible objects *)

val get_objects : t -> Accessible.accessible_t list
(** Gets the list of objects this boxed type holds. *)
