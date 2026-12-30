(* GENERATED CODE - DO NOT EDIT *)
(* Glyph: Glyph *)

(** Bindings for [Glyph].

    Layer 2 code can use {!Occairo.Glyph}, with the same [t]. *)

type t = { index : int; x : float; y : float }

val make : index:int -> x:float -> y:float -> t
(** A record with these fields. *)

external of_value : Gobject.Value.t -> t = "ml_cairo_glyph_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_cairo_glyph_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_cairo_glyph_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_cairo_glyph_get_type"

(* Methods *)
