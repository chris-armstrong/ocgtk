(** A render node for a conic gradient.

    Its methods, signals and properties are on
    {!class-type-conic_gradient_node_t}. Its constructors are under
    {!section-constructors}. The functions it is built on are in
    {!Ocgsk.Raw.Conic_gradient_node}. *)

(** {1:class Class} *)

(** {b The methods, signals and properties of a [ConicGradientNode].}

    Inherits from:
    {{!Ocgsk.Render_node.class-type-render_node_t}Ocgsk.Render_node}

    A render node for a conic gradient. *)
class type conic_gradient_node_t = object
  inherit Render_node.render_node_t

  (** {2:methods Methods} *)

  method get_angle : unit -> float
  (** Retrieves the angle for the gradient in radians, normalized in \[0, 2 *
      PI\].

      The angle is starting at the top and going clockwise, as expressed in the
      css specification:

      angle = 90 - [gsk_conic_gradient_node_get_rotation ()] *)

  method get_center : unit -> Ocgraphene.Raw.Point.t
  (** Retrieves the center pointer for the gradient. *)

  method get_color_stops : unit -> Raw.Color_stop.t array
  (** Retrieves the color stops in the gradient. *)

  method get_n_color_stops : unit -> Gsize.t
  (** Retrieves the number of color stops in the gradient. *)

  method get_rotation : unit -> float
  (** Retrieves the rotation for the gradient in degrees. *)

  (** {2:conversions Conversions} *)

  method as_conic_gradient_node : Raw.Conic_gradient_node.t
end

class conic_gradient_node : Raw.Conic_gradient_node.t -> conic_gradient_node_t
(** Wraps a raw handle of {!Ocgsk.Raw.Conic_gradient_node.t}. *)

(** {1:constructors Constructors} *)

val new_ :
  Ocgraphene.Raw.Rect.t ->
  Ocgraphene.Raw.Point.t ->
  float ->
  Raw.Color_stop.t array ->
  conic_gradient_node_t
(** Creates a [GskRenderNode] that draws a conic gradient.

    The conic gradient starts around [center] in the direction of [rotation]. A
    rotation of 0 means that the gradient points up. Color stops are then added
    clockwise. *)
