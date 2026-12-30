(* GENERATED CODE - DO NOT EDIT *)
(* TextCluster: TextCluster *)

(** Bindings for [TextCluster].

    Layer 2 code can use {!Occairo.Text_cluster}, with the same [t]. *)

type t = { num_bytes : int; num_glyphs : int }

val make : num_bytes:int -> num_glyphs:int -> t
(** A record with these fields. *)

external of_value : Gobject.Value.t -> t = "ml_cairo_text_cluster_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_cairo_text_cluster_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_cairo_text_cluster_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_cairo_text_cluster_get_type"

(* Methods *)
