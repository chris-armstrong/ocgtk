(* GENERATED CODE - DO NOT EDIT *)
(* DragSurfaceSize: DragSurfaceSize *)

(** Contains information that is useful to compute the size of a drag surface.

    Layer 2 code can use {!Ocgdk.Drag_surface_size}, with the same [t]. *)

type t = [ `gdk_drag_surface_size ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gdk_drag_surface_size_get_type"

(* Methods *)

external set_size : t -> int -> int -> unit
  = "ml_gdk_drag_surface_size_set_size"
(** Sets the size the drag surface prefers to be resized to. *)
