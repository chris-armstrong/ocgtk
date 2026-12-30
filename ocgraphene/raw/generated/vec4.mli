(* GENERATED CODE - DO NOT EDIT *)
(* Vec4, a member of the cyclic module Vec3_and__vec4 *)

(** A structure capable of holding a vector with four dimensions: x, y, z, and
    w.

    The contents of the #graphene_vec4_t structure are private and should never
    be accessed directly.

    Layer 2 code can use {!Ocgraphene.Vec4}, with the same [t]. *)

include module type of struct
  include Vec3_and__vec4.Vec4
end
