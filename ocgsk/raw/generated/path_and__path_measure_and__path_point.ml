(* GENERATED CODE - DO NOT EDIT *)
(* Combined modules for cyclic dependencies *)

module rec Path : sig
  type t = [ `gsk_path ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_gsk_path_get_type"

  (* Methods *)

  external to_string : t -> string = "ml_gsk_path_to_string"
  (** Converts the path into a human-readable string.

      You can use this function in a debugger to get a quick overview of the
      path.

      This is a wrapper around [Gsk.Path.print], see that function for details.
  *)

  external to_cairo : t -> Occairo_raw.Context.t -> unit
    = "ml_gsk_path_to_cairo"
  (** Appends the path to a cairo context for drawing with Cairo.

      This may cause some suboptimal conversions to be performed as Cairo does
      not support all features of [GskPath].

      This function does not clear the existing Cairo path. Call
      [cairo_new_path ()] if you want this. *)

  external ref : t -> t = "ml_gsk_path_ref"
  (** Increases the reference count of a path by one. *)

  external is_empty : t -> bool = "ml_gsk_path_is_empty"
  (** Checks if the path is empty, i.e. contains no lines or curves. *)

  external is_closed : t -> bool = "ml_gsk_path_is_closed"
  (** Returns if the path represents a single closed contour. *)

  external in_fill : t -> Ocgraphene_raw.Point.t -> Ocgsk_enums.fillrule -> bool
    = "ml_gsk_path_in_fill"
  (** Returns whether a point is inside the fill area of a path.

      Note that this function assumes that filling a contour implicitly closes
      it. *)

  external get_stroke_bounds : t -> Stroke.t -> bool * Ocgraphene_raw.Rect.t
    = "ml_gsk_path_get_stroke_bounds"
  (** Computes the bounds for stroking the given path with the given parameters.

      The returned bounds may be larger than necessary, because this function
      aims to be fast, not accurate. The bounds are guaranteed to contain the
      area affected by the stroke, including protrusions like miters. *)

  external get_start_point : t -> bool * Path_point.t
    = "ml_gsk_path_get_start_point"
  (** Gets the start point of the path.

      An empty path has no points, so false is returned in this case. *)

  external get_end_point : t -> bool * Path_point.t
    = "ml_gsk_path_get_end_point"
  (** Gets the end point of the path.

      An empty path has no points, so false is returned in this case. *)

  external get_closest_point :
    t -> Ocgraphene_raw.Point.t -> float -> bool * Path_point.t * float
    = "ml_gsk_path_get_closest_point"
  (** Computes the closest point on the path to the given point.

      If there is no point closer than the given threshold, false is returned.
  *)

  external get_bounds : t -> bool * Ocgraphene_raw.Rect.t
    = "ml_gsk_path_get_bounds"
  (** Computes the bounds of the given path.

      The returned bounds may be larger than necessary, because this function
      aims to be fast, not accurate. The bounds are guaranteed to contain the
      path.

      It is possible that the returned rectangle has 0 width and/or height. This
      can happen when the path only describes a point or an axis-aligned line.

      If the path is empty, false is returned and [bounds] are set to
      [graphene_rect_zero ()]. This is different from the case where the path is
      a single point at the origin, where the [bounds] will also be set to the
      zero rectangle but true will be returned. *)
end = struct
  type t = [ `gsk_path ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_gsk_path_get_type"

  (* Methods *)

  external to_string : t -> string = "ml_gsk_path_to_string"
  (** Converts the path into a human-readable string.

      You can use this function in a debugger to get a quick overview of the
      path.

      This is a wrapper around [Gsk.Path.print], see that function for details.
  *)

  external to_cairo : t -> Occairo_raw.Context.t -> unit
    = "ml_gsk_path_to_cairo"
  (** Appends the path to a cairo context for drawing with Cairo.

      This may cause some suboptimal conversions to be performed as Cairo does
      not support all features of [GskPath].

      This function does not clear the existing Cairo path. Call
      [cairo_new_path ()] if you want this. *)

  external ref : t -> t = "ml_gsk_path_ref"
  (** Increases the reference count of a path by one. *)

  external is_empty : t -> bool = "ml_gsk_path_is_empty"
  (** Checks if the path is empty, i.e. contains no lines or curves. *)

  external is_closed : t -> bool = "ml_gsk_path_is_closed"
  (** Returns if the path represents a single closed contour. *)

  external in_fill : t -> Ocgraphene_raw.Point.t -> Ocgsk_enums.fillrule -> bool
    = "ml_gsk_path_in_fill"
  (** Returns whether a point is inside the fill area of a path.

      Note that this function assumes that filling a contour implicitly closes
      it. *)

  external get_stroke_bounds : t -> Stroke.t -> bool * Ocgraphene_raw.Rect.t
    = "ml_gsk_path_get_stroke_bounds"
  (** Computes the bounds for stroking the given path with the given parameters.

      The returned bounds may be larger than necessary, because this function
      aims to be fast, not accurate. The bounds are guaranteed to contain the
      area affected by the stroke, including protrusions like miters. *)

  external get_start_point : t -> bool * Path_point.t
    = "ml_gsk_path_get_start_point"
  (** Gets the start point of the path.

      An empty path has no points, so false is returned in this case. *)

  external get_end_point : t -> bool * Path_point.t
    = "ml_gsk_path_get_end_point"
  (** Gets the end point of the path.

      An empty path has no points, so false is returned in this case. *)

  external get_closest_point :
    t -> Ocgraphene_raw.Point.t -> float -> bool * Path_point.t * float
    = "ml_gsk_path_get_closest_point"
  (** Computes the closest point on the path to the given point.

      If there is no point closer than the given threshold, false is returned.
  *)

  external get_bounds : t -> bool * Ocgraphene_raw.Rect.t
    = "ml_gsk_path_get_bounds"
  (** Computes the bounds of the given path.

      The returned bounds may be larger than necessary, because this function
      aims to be fast, not accurate. The bounds are guaranteed to contain the
      path.

      It is possible that the returned rectangle has 0 width and/or height. This
      can happen when the path only describes a point or an axis-aligned line.

      If the path is empty, false is returned and [bounds] are set to
      [graphene_rect_zero ()]. This is different from the case where the path is
      a single point at the origin, where the [bounds] will also be set to the
      zero rectangle but true will be returned. *)
end

and Path_measure : sig
  type t = [ `gsk_path_measure ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_gsk_path_measure_get_type"

  external new_ : Path.t -> t = "ml_gsk_path_measure_new"
  (** Creates a measure object for the given [path] with the default tolerance.
  *)

  external new_with_tolerance : Path.t -> float -> t
    = "ml_gsk_path_measure_new_with_tolerance"
  (** Creates a measure object for the given [path] and [tolerance]. *)

  (* Methods *)

  external ref : t -> t = "ml_gsk_path_measure_ref"
  (** Increases the reference count of a [GskPathMeasure] by one. *)

  external get_tolerance : t -> float = "ml_gsk_path_measure_get_tolerance"
  (** Returns the tolerance that the measure was created with. *)

  external get_point : t -> float -> bool * Path_point.t
    = "ml_gsk_path_measure_get_point"
  (** Gets the point at the given distance into the path.

      An empty path has no points, so false is returned in that case. *)

  external get_path : t -> Path.t = "ml_gsk_path_measure_get_path"
  (** Returns the path that the measure was created for. *)

  external get_length : t -> float = "ml_gsk_path_measure_get_length"
  (** Gets the length of the path being measured.

      The length is cached, so this function does not do any work. *)
end = struct
  type t = [ `gsk_path_measure ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_gsk_path_measure_get_type"

  external new_ : Path.t -> t = "ml_gsk_path_measure_new"
  (** Creates a measure object for the given [path] with the default tolerance.
  *)

  external new_with_tolerance : Path.t -> float -> t
    = "ml_gsk_path_measure_new_with_tolerance"
  (** Creates a measure object for the given [path] and [tolerance]. *)

  (* Methods *)

  external ref : t -> t = "ml_gsk_path_measure_ref"
  (** Increases the reference count of a [GskPathMeasure] by one. *)

  external get_tolerance : t -> float = "ml_gsk_path_measure_get_tolerance"
  (** Returns the tolerance that the measure was created with. *)

  external get_point : t -> float -> bool * Path_point.t
    = "ml_gsk_path_measure_get_point"
  (** Gets the point at the given distance into the path.

      An empty path has no points, so false is returned in that case. *)

  external get_path : t -> Path.t = "ml_gsk_path_measure_get_path"
  (** Returns the path that the measure was created for. *)

  external get_length : t -> float = "ml_gsk_path_measure_get_length"
  (** Gets the length of the path being measured.

      The length is cached, so this function does not do any work. *)
end

and Path_point : sig
  type t = [ `gsk_path_point ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_gsk_path_point_get_type"

  (* Methods *)

  external get_tangent :
    t -> Path.t -> Ocgsk_enums.pathdirection -> Ocgraphene_raw.Vec2.t
    = "ml_gsk_path_point_get_tangent"
  (** Gets the tangent of the path at the point.

      Note that certain points on a path may not have a single tangent, such as
      sharp turns. At such points, there are two tangents — the direction of the
      path going into the point, and the direction coming out of it. The
      [direction] argument lets you choose which one to get.

      If the path is just a single point (e.g. a circle with radius zero), then
      the tangent is set to [0, 0].

      If you want to orient something in the direction of the path,
      {{!Ocgsk.Raw.Path_point.val-get_rotation}[Gsk.PathPoint.get_rotation]} may
      be more convenient to use. *)

  external get_rotation : t -> Path.t -> Ocgsk_enums.pathdirection -> float
    = "ml_gsk_path_point_get_rotation"
  (** Gets the direction of the tangent at a given point.

      This is a convenience variant of
      {{!Ocgsk.Raw.Path_point.val-get_tangent}[Gsk.PathPoint.get_tangent]} that
      returns the angle between the tangent and the X axis. The angle can e.g.
      be used in [gtk_snapshot_rotate ()]. *)

  external get_position : t -> Path.t -> Ocgraphene_raw.Point.t
    = "ml_gsk_path_point_get_position"
  (** Gets the position of the point. *)

  external get_distance : t -> Path_measure.t -> float
    = "ml_gsk_path_point_get_distance"
  (** Returns the distance from the beginning of the path to the point. *)

  external get_curvature :
    t ->
    Path.t ->
    Ocgsk_enums.pathdirection ->
    float * Ocgraphene_raw.Point.t option = "ml_gsk_path_point_get_curvature"
  (** Calculates the curvature of the path at the point.

      Optionally, returns the center of the osculating circle as well. The
      curvature is the inverse of the radius of the osculating circle.

      Lines have a curvature of zero (indicating an osculating circle of
      infinite radius). In this case, the [center] is not modified.

      Circles with a radius of zero have [INFINITY] as curvature

      Note that certain points on a path may not have a single curvature, such
      as sharp turns. At such points, there are two curvatures — the (limit of)
      the curvature of the path going into the point, and the (limit of) the
      curvature of the path coming out of it. The [direction] argument lets you
      choose which one to get.

      Osculating circle *)

  external equal : t -> t -> bool = "ml_gsk_path_point_equal"
  (** Returns whether the two path points refer to the same location on all
      paths.

      Note that the start- and endpoint of a closed contour will compare
      nonequal according to this definition. Use
      {{!Ocgsk.Raw.Path.val-is_closed}[Gsk.Path.is_closed]} to find out if the
      start- and endpoint of a concrete path refer to the same location. *)

  external compare : t -> t -> int = "ml_gsk_path_point_compare"
  (** Returns whether [point1] is before or after [point2]. *)
end = struct
  type t = [ `gsk_path_point ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_gsk_path_point_get_type"

  (* Methods *)

  external get_tangent :
    t -> Path.t -> Ocgsk_enums.pathdirection -> Ocgraphene_raw.Vec2.t
    = "ml_gsk_path_point_get_tangent"
  (** Gets the tangent of the path at the point.

      Note that certain points on a path may not have a single tangent, such as
      sharp turns. At such points, there are two tangents — the direction of the
      path going into the point, and the direction coming out of it. The
      [direction] argument lets you choose which one to get.

      If the path is just a single point (e.g. a circle with radius zero), then
      the tangent is set to [0, 0].

      If you want to orient something in the direction of the path,
      {{!Ocgsk.Raw.Path_point.val-get_rotation}[Gsk.PathPoint.get_rotation]} may
      be more convenient to use. *)

  external get_rotation : t -> Path.t -> Ocgsk_enums.pathdirection -> float
    = "ml_gsk_path_point_get_rotation"
  (** Gets the direction of the tangent at a given point.

      This is a convenience variant of
      {{!Ocgsk.Raw.Path_point.val-get_tangent}[Gsk.PathPoint.get_tangent]} that
      returns the angle between the tangent and the X axis. The angle can e.g.
      be used in [gtk_snapshot_rotate ()]. *)

  external get_position : t -> Path.t -> Ocgraphene_raw.Point.t
    = "ml_gsk_path_point_get_position"
  (** Gets the position of the point. *)

  external get_distance : t -> Path_measure.t -> float
    = "ml_gsk_path_point_get_distance"
  (** Returns the distance from the beginning of the path to the point. *)

  external get_curvature :
    t ->
    Path.t ->
    Ocgsk_enums.pathdirection ->
    float * Ocgraphene_raw.Point.t option = "ml_gsk_path_point_get_curvature"
  (** Calculates the curvature of the path at the point.

      Optionally, returns the center of the osculating circle as well. The
      curvature is the inverse of the radius of the osculating circle.

      Lines have a curvature of zero (indicating an osculating circle of
      infinite radius). In this case, the [center] is not modified.

      Circles with a radius of zero have [INFINITY] as curvature

      Note that certain points on a path may not have a single curvature, such
      as sharp turns. At such points, there are two curvatures — the (limit of)
      the curvature of the path going into the point, and the (limit of) the
      curvature of the path coming out of it. The [direction] argument lets you
      choose which one to get.

      Osculating circle *)

  external equal : t -> t -> bool = "ml_gsk_path_point_equal"
  (** Returns whether the two path points refer to the same location on all
      paths.

      Note that the start- and endpoint of a closed contour will compare
      nonequal according to this definition. Use
      {{!Ocgsk.Raw.Path.val-is_closed}[Gsk.Path.is_closed]} to find out if the
      start- and endpoint of a concrete path refer to the same location. *)

  external compare : t -> t -> int = "ml_gsk_path_point_compare"
  (** Returns whether [point1] is before or after [point2]. *)
end
