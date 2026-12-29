(* GENERATED CODE - DO NOT EDIT *)

(** Describes lines and curves that are more complex than simple rectangles.

    Paths can used for rendering (filling or stroking) and for animations (e.g.
    as trajectories).

    [GskPath] is an immutable, opaque, reference-counted struct. After creation,
    you cannot change the types it represents. Instead, new [GskPath] objects
    have to be created. The {{!Ocgsk.Path_builder}[Gsk.PathBuilder]} structure
    is meant to help in this endeavor.

    Conceptually, a path consists of zero or more contours (continuous,
    connected curves), each of which may or may not be closed. Contours are
    typically constructed from Bézier segments.

    A Path

    The same type and functions as {!Ocgsk.Raw.Path}. *)

include module type of struct
  include Raw.Path
end
