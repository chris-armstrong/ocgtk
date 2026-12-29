(* GENERATED CODE - DO NOT EDIT *)

(** Represents a point on a path.

    It can be queried for properties of the path at that point, such as its
    tangent or its curvature.

    To obtain a [GskPathPoint], use
    {{!Ocgsk.Path.val-get_closest_point}[Gsk.Path.get_closest_point]},
    {{!Ocgsk.Path.val-get_start_point}[Gsk.Path.get_start_point]},
    {{!Ocgsk.Path.val-get_end_point}[Gsk.Path.get_end_point]} or
    {{!Ocgsk.Path_measure.val-get_point}[Gsk.PathMeasure.get_point]}.

    Note that [GskPathPoint] structs are meant to be stack-allocated, and don't
    hold a reference to the path object they are obtained from. It is the
    callers responsibility to keep a reference to the path as long as the
    [GskPathPoint] is used.

    The same type and functions as {!Ocgsk.Raw.Path_point}. *)

include module type of struct
  include Raw.Path_point
end
