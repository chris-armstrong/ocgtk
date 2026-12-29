(* GENERATED CODE - DO NOT EDIT *)
(* Ray, a member of the cyclic module Euler_and__matrix_and__plane_and__quaternion_and__ray_and__triangle *)

(** A ray emitted from an origin in a given direction.

    The contents of the [graphene_ray_t] structure are private, and should not
    be modified directly.

    Layer 2 code can use {!Ocgraphene.Ray}, with the same [t]. *)

include module type of struct
  include
    Euler_and__matrix_and__plane_and__quaternion_and__ray_and__triangle.Ray
end
