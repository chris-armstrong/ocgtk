(* GENERATED CODE - DO NOT EDIT *)
(* Size: Size *)

(** A size.

    Layer 2 code can use {!Ocgraphene.Size}, with the same [t]. *)

type t = { width : float;  (** the width *) height : float  (** the height *) }

val make : width:float -> height:float -> t
(** A record with these fields. *)

external of_value : Gobject.Value.t -> t = "ml_graphene_size_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_graphene_size_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_graphene_size_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_graphene_size_get_type"

(* Methods *)

external scale : t -> float -> t = "ml_graphene_size_scale"
(** Scales the components of a #graphene_size_t using the given [factor]. *)

external interpolate : t -> t -> float -> t = "ml_graphene_size_interpolate"
(** Linearly interpolates the two given #graphene_size_t using the given
    interpolation [factor]. *)

external init_from_size : t -> t = "ml_graphene_size_init_from_size"
(** Initializes a #graphene_size_t using the width and height of the given
    [src]. *)

external init : float -> float -> t = "ml_graphene_size_init"
(** Initializes a #graphene_size_t using the given [width] and [height]. *)

external equal : t -> t -> bool = "ml_graphene_size_equal"
(** Checks whether the two give #graphene_size_t are equal. *)
