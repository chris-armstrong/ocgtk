(* GENERATED CODE - DO NOT EDIT *)
(* Matrix, a member of the cyclic module Euler_and__matrix_and__plane_and__quaternion_and__ray_and__triangle *)

(** A structure capable of holding a 4x4 matrix.

    The contents of the #graphene_matrix_t structure are private and should
    never be accessed directly.

    Layer 2 code can use {!Ocgraphene.Matrix}, with the same [t]. *)

include module type of struct
  include
    Euler_and__matrix_and__plane_and__quaternion_and__ray_and__triangle.Matrix
end
