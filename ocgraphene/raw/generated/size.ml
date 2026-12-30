(* GENERATED CODE - DO NOT EDIT *)
(* Size: Size *)

(** A size.

    Layer 2 code can use {!Ocgraphene.Size}, with the same [t]. *)

type t = [ `graphene_size ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_graphene_size_get_type"

external alloc : unit -> t = "ml_graphene_size_alloc"
(** Allocates a new #graphene_size_t.

    The contents of the returned value are undefined. *)

(* Methods *)

external scale : t -> float -> t = "ml_graphene_size_scale"
(** Scales the components of a #graphene_size_t using the given [factor]. *)

external interpolate : t -> t -> float -> t = "ml_graphene_size_interpolate"
(** Linearly interpolates the two given #graphene_size_t using the given
    interpolation [factor]. *)

external init_from_size : t -> t -> t = "ml_graphene_size_init_from_size"
(** Initializes a #graphene_size_t using the width and height of the given
    [src]. *)

external init : t -> float -> float -> t = "ml_graphene_size_init"
(** Initializes a #graphene_size_t using the given [width] and [height]. *)

external equal : t -> t -> bool = "ml_graphene_size_equal"
(** Checks whether the two give #graphene_size_t are equal. *)
