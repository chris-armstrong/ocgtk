(* GENERATED CODE - DO NOT EDIT *)
(* Rectangle: Rectangle *)

(** Bindings for [Rectangle].

    Layer 2 code can use {!Occairo.Rectangle}, with the same [t]. *)

type t = { x : float; y : float; width : float; height : float }

val make : x:float -> y:float -> width:float -> height:float -> t
(** A record with these fields. *)

external of_value : Gobject.Value.t -> t = "ml_cairo_rectangle_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_cairo_rectangle_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_cairo_rectangle_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_cairo_rectangle_get_type"

(* Methods *)
