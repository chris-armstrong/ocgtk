(* GENERATED CODE - DO NOT EDIT *)
(* Path, a member of the cyclic module Path_and__path_measure_and__path_point *)

(** Describes lines and curves that are more complex than simple rectangles.

    Paths can used for rendering (filling or stroking) and for animations (e.g.
    as trajectories).

    [GskPath] is an immutable, opaque, reference-counted struct. After creation,
    you cannot change the types it represents. Instead, new [GskPath] objects
    have to be created. The {{!Ocgsk.Raw.Path_builder}[Gsk.PathBuilder]}
    structure is meant to help in this endeavor.

    Conceptually, a path consists of zero or more contours (continuous,
    connected curves), each of which may or may not be closed. Contours are
    typically constructed from Bézier segments.

    A Path

    Layer 2 code can use {!Ocgsk.Path}, with the same [t]. *)

include module type of struct
  include Path_and__path_measure_and__path_point.Path
end
