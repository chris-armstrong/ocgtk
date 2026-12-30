(* GENERATED CODE - DO NOT EDIT *)
(* Plane, a member of the cyclic module Euler_and__matrix_and__plane_and__quaternion_and__ray_and__triangle *)

(** A 2D plane that extends infinitely in a 3D volume.

    The contents of the [graphene_plane_t] are private, and should not be
    modified directly.

    Layer 2 code can use {!Ocgraphene.Plane}, with the same [t]. *)

include module type of struct
  include
    Euler_and__matrix_and__plane_and__quaternion_and__ray_and__triangle.Plane
end
