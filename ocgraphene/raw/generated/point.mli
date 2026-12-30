(* GENERATED CODE - DO NOT EDIT *)
(* Point: Point *)

(** A point with two coordinates.

    Layer 2 code can use {!Ocgraphene.Point}, with the same [t]. *)

type t = {
  x : float;  (** the X coordinate of the point *)
  y : float;  (** the Y coordinate of the point *)
}

val make : x:float -> y:float -> t
(** A record with these fields. *)

external of_value : Gobject.Value.t -> t = "ml_graphene_point_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_graphene_point_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_graphene_point_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_graphene_point_get_type"

(* Methods *)

external to_vec2 : t -> Vec2.t = "ml_graphene_point_to_vec2"
(** Stores the coordinates of the given #graphene_point_t into a
    #graphene_vec2_t. *)

external near : t -> t -> float -> bool = "ml_graphene_point_near"
(** Checks whether the two points [a] and [b] are within the threshold of
    [epsilon]. *)

external interpolate : t -> t -> float -> t = "ml_graphene_point_interpolate"
(** Linearly interpolates the coordinates of [a] and [b] using the given
    [factor]. *)

external init_from_vec2 : Vec2.t -> t = "ml_graphene_point_init_from_vec2"
(** Initializes [p] with the coordinates inside the given #graphene_vec2_t. *)

external init_from_point : t -> t = "ml_graphene_point_init_from_point"
(** Initializes [p] with the same coordinates of [src]. *)

external init : float -> float -> t = "ml_graphene_point_init"
(** Initializes [p] to the given [x] and [y] coordinates.

    It's safe to call this function multiple times. *)

external equal : t -> t -> bool = "ml_graphene_point_equal"
(** Checks if the two points [a] and [b] point to the same coordinates.

    This function accounts for floating point fluctuations; if you want to
    control the fuzziness of the match, you can use
    {{!Ocgraphene.Raw.Point.val-near}[graphene_point_near ()]} instead. *)

external distance : t -> t -> float * float * float
  = "ml_graphene_point_distance"
(** Computes the distance between [a] and [b]. *)
