(* GENERATED CODE - DO NOT EDIT *)
(* Border: Border *)

(** Specifies a border around a rectangular area.

    Each side can have a different width.

    Layer 2 code can use {!Ocgtk.Border}, with the same [t]. *)

type t = { left : Int16.t; right : Int16.t; top : Int16.t; bottom : Int16.t }

let make ~left ~right ~top ~bottom = { left; right; top; bottom }

external of_value : Gobject.Value.t -> t = "ml_gtk_border_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_gtk_border_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_gtk_border_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_gtk_border_get_type"

external new_ : unit -> t = "ml_gtk_border_new"
(** Allocates a new [GtkBorder] struct and initializes its elements to zero. *)

(* Methods *)
