class type radial_gradient_node_t = object
  inherit Render_node.render_node_t

  (** {2:methods Methods} *)

  method get_center : unit -> Ocgraphene.Raw.Point.t
  (** Retrieves the center pointer for the gradient. *)

  method get_color_stops : unit -> Raw.Color_stop.t array
  (** Retrieves the color stops in the gradient. *)

  method get_end : unit -> float
  (** Retrieves the end value for the gradient. *)

  method get_hradius : unit -> float
  (** Retrieves the horizontal radius for the gradient. *)

  method get_n_color_stops : unit -> Gsize.t
  (** Retrieves the number of color stops in the gradient. *)

  method get_start : unit -> float
  (** Retrieves the start value for the gradient. *)

  method get_vradius : unit -> float
  (** Retrieves the vertical radius for the gradient. *)

  (** {2:conversions Conversions} *)

  method as_radial_gradient_node : Raw.Radial_gradient_node.t
end

(* High-level class for RadialGradientNode *)
class radial_gradient_node (obj : Raw.Radial_gradient_node.t) :
  radial_gradient_node_t =
  object (self)
    inherit Render_node.render_node (obj :> Raw.Render_node.t)

    method get_center : unit -> Ocgraphene.Raw.Point.t =
      fun () -> Raw.Radial_gradient_node.get_center obj

    method get_color_stops : unit -> Raw.Color_stop.t array =
      fun () -> Raw.Radial_gradient_node.get_color_stops obj

    method get_end : unit -> float =
      fun () -> Raw.Radial_gradient_node.get_end obj

    method get_hradius : unit -> float =
      fun () -> Raw.Radial_gradient_node.get_hradius obj

    method get_n_color_stops : unit -> Gsize.t =
      fun () -> Raw.Radial_gradient_node.get_n_color_stops obj

    method get_start : unit -> float =
      fun () -> Raw.Radial_gradient_node.get_start obj

    method get_vradius : unit -> float =
      fun () -> Raw.Radial_gradient_node.get_vradius obj

    method as_radial_gradient_node = obj
  end

let new_ (bounds : Ocgraphene.Raw.Rect.t) (center : Ocgraphene.Raw.Point.t)
    (hradius : float) (vradius : float) (start : float) (end_ : float)
    (color_stops : Raw.Color_stop.t array) : radial_gradient_node_t =
  let obj_ =
    Raw.Radial_gradient_node.new_ bounds center hradius vradius start end_
      color_stops
  in
  new radial_gradient_node obj_
