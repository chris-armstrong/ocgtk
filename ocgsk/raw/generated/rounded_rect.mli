(* GENERATED CODE - DO NOT EDIT *)
(* RoundedRect: RoundedRect *)

(** A rectangular region with rounded corners.

    Application code should normalize rectangles using
    {{!Ocgsk.Raw.Rounded_rect.val-normalize}[Gsk.RoundedRect.normalize]}; this
    function will ensure that the bounds of the rectangle are normalized and
    ensure that the corner values are positive and the corners do not overlap.

    All functions taking a [GskRoundedRect] as an argument will internally
    operate on a normalized copy; all functions returning a [GskRoundedRect]
    will always return a normalized one.

    The algorithm used for normalizing corner sizes is described in
    {{:https://drafts.csswg.org/css-backgrounds-3/#border-radius}the CSS
     specification}.

    Layer 2 code can use {!Ocgsk.Rounded_rect}, with the same [t]. *)

type t = {
  bounds : Ocgraphene_raw.Rect.t;  (** the bounds of the rectangle *)
  corner : Ocgraphene_raw.Size.t array;  (** the size of the 4 rounded corners *)
}

val make :
  bounds:Ocgraphene_raw.Rect.t -> corner:Ocgraphene_raw.Size.t array -> t
(** A record with these fields. *)

(* Methods *)

external shrink : t -> float -> float -> float -> float -> t
  = "ml_gsk_rounded_rect_shrink"
(** Shrinks (or grows) a rounded rectangle by moving the 4 sides according to
    the offsets given.

    The corner radii will be changed in a way that tries to keep the center of
    the corner circle intact. This emulates CSS behavior.

    This function also works for growing rounded rectangles if you pass negative
    values for the [top], [right], [bottom] or [left]. *)

external offset : t -> float -> float -> t = "ml_gsk_rounded_rect_offset"
(** Offsets the rounded rectangle's origin by [dx] and [dy].

    The size and corners of the rounded rectangle are unchanged. *)

external normalize : t -> t = "ml_gsk_rounded_rect_normalize"
(** Normalizes a rounded rectangle.

    This function will ensure that the bounds of the rounded rectangle are
    normalized and ensure that the corner values are positive and the corners do
    not overlap. *)

external is_rectilinear : t -> bool = "ml_gsk_rounded_rect_is_rectilinear"
(** Checks if all corners of a rounded rectangle are right angles and the
    rectangle covers all of its bounds.

    This information can be used to decide if
    {{!Ocgsk.Raw.Clip_node.val-new_}[Gsk.ClipNode.new]} or
    {{!Ocgsk.Raw.Rounded_clip_node.val-new_}[Gsk.RoundedClipNode.new]} should be
    called. *)

external intersects_rect : t -> Ocgraphene_raw.Rect.t -> bool
  = "ml_gsk_rounded_rect_intersects_rect"
(** Checks if part a rectangle is contained inside the rounded rectangle. *)

external init_from_rect : Ocgraphene_raw.Rect.t -> float -> t
  = "ml_gsk_rounded_rect_init_from_rect"
(** Initializes a rounded rectangle to the given bounds and sets the radius of
    all four corners equally. *)

external init :
  Ocgraphene_raw.Rect.t ->
  Ocgraphene_raw.Size.t ->
  Ocgraphene_raw.Size.t ->
  Ocgraphene_raw.Size.t ->
  Ocgraphene_raw.Size.t ->
  t = "ml_gsk_rounded_rect_init"
(** Initializes a rounded rectangle with the given values.

    This function will implicitly normalize the rounded rectangle before
    returning. *)

external contains_rect : t -> Ocgraphene_raw.Rect.t -> bool
  = "ml_gsk_rounded_rect_contains_rect"
(** Checks if the given rectangle is contained inside the rounded rectangle. *)

external contains_point : t -> Ocgraphene_raw.Point.t -> bool
  = "ml_gsk_rounded_rect_contains_point"
(** Checks if the given point is inside the rounded rectangle. *)
