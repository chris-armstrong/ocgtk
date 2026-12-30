(* GENERATED CODE - DO NOT EDIT *)
(* Border: Border *)

(** Specifies a border around a rectangular area.

    Each side can have a different width.

    Layer 2 code can use {!Ocgtk.Border}, with the same [t]. *)

type t = [ `gtk_border ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gtk_border_get_type"

external new_ : unit -> t = "ml_gtk_border_new"
(** Allocates a new [GtkBorder] struct and initializes its elements to zero. *)

(* Methods *)
