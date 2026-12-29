(* GENERATED CODE - DO NOT EDIT *)
(* Quaternion, a member of the cyclic module Euler_and__matrix_and__plane_and__quaternion_and__ray_and__triangle *)

(** A quaternion.

    The contents of the #graphene_quaternion_t structure are private and should
    never be accessed directly.

    Layer 2 code can use {!Ocgraphene.Quaternion}, with the same [t]. *)

include module type of struct
  include
    Euler_and__matrix_and__plane_and__quaternion_and__ray_and__triangle
    .Quaternion
end
