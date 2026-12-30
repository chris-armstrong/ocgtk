class type cairo_node_t = object
  inherit Render_node.render_node_t

  (** {2:methods Methods} *)

  method get_draw_context : unit -> Occairo.Raw.Context.t
  (** Creates a Cairo context for drawing using the surface associated to the
      render node.

      If no surface exists yet, a surface will be created optimized for
      rendering to [renderer]. *)

  method get_surface : unit -> Occairo.Raw.Surface.t
  (** Retrieves the Cairo surface used by the render node. *)

  (** {2:conversions Conversions} *)

  method as_cairo_node : Raw.Cairo_node.t
end

(* High-level class for CairoNode *)
class cairo_node (obj : Raw.Cairo_node.t) : cairo_node_t =
  object (self)
    inherit Render_node.render_node (obj :> Raw.Render_node.t)

    method get_draw_context : unit -> Occairo.Raw.Context.t =
      fun () -> Raw.Cairo_node.get_draw_context obj

    method get_surface : unit -> Occairo.Raw.Surface.t =
      fun () -> Raw.Cairo_node.get_surface obj

    method as_cairo_node = obj
  end

let new_ (bounds : Ocgraphene.Raw.Rect.t) : cairo_node_t =
  let obj_ = Raw.Cairo_node.new_ bounds in
  new cairo_node obj_
