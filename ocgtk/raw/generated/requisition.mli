(* GENERATED CODE - DO NOT EDIT *)
(* Requisition: Requisition *)

(** Represents the desired size of a widget.

    See GtkWidget’s geometry management section for more information.

    Layer 2 code can use {!Ocgtk.Requisition}, with the same [t]. *)

type t = {
  width : int;  (** the widget’s desired width *)
  height : int;  (** the widget’s desired height *)
}

val make : width:int -> height:int -> t
(** A record with these fields. *)

external of_value : Gobject.Value.t -> t = "ml_gtk_requisition_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_gtk_requisition_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_gtk_requisition_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_gtk_requisition_get_type"

external new_ : unit -> t = "ml_gtk_requisition_new"
(** Allocates a new [GtkRequisition].

    The struct is initialized to zero. *)

(* Methods *)
