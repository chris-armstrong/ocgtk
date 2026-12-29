(* GENERATED CODE - DO NOT EDIT *)
(* Requisition: Requisition *)

(** Represents the desired size of a widget.

    See GtkWidget’s geometry management section for more information.

    Layer 2 code can use {!Ocgtk.Requisition}, with the same [t]. *)

type t = [ `gtk_requisition ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gtk_requisition_get_type"

external new_ : unit -> t = "ml_gtk_requisition_new"
(** Allocates a new [GtkRequisition].

    The struct is initialized to zero. *)

(* Methods *)
