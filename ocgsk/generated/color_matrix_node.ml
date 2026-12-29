class type color_matrix_node_t = object
  inherit Render_node.render_node_t

  (** {2:methods Methods} *)

  method get_child : unit -> Render_node.render_node_t
  (** Gets the child node that is getting its colors modified by the given
      [node]. *)

  method get_color_matrix : unit -> Ocgraphene.Raw.Matrix.t
  (** Retrieves the color matrix used by the [node]. *)

  method get_color_offset : unit -> Ocgraphene.Raw.Vec4.t
  (** Retrieves the color offset used by the [node]. *)

  (** {2:conversions Conversions} *)

  method as_color_matrix_node : Raw.Color_matrix_node.t
end

(* High-level class for ColorMatrixNode *)
class color_matrix_node (obj : Raw.Color_matrix_node.t) : color_matrix_node_t =
  object (self)
    inherit Render_node.render_node (obj :> Raw.Render_node.t)

    method get_child : unit -> Render_node.render_node_t =
      fun () ->
        new Render_node.render_node (Raw.Color_matrix_node.get_child obj)

    method get_color_matrix : unit -> Ocgraphene.Raw.Matrix.t =
      fun () -> Raw.Color_matrix_node.get_color_matrix obj

    method get_color_offset : unit -> Ocgraphene.Raw.Vec4.t =
      fun () -> Raw.Color_matrix_node.get_color_offset obj

    method as_color_matrix_node = obj
  end

let new_ (child : Render_node.render_node_t)
    (color_matrix : Ocgraphene.Raw.Matrix.t)
    (color_offset : Ocgraphene.Raw.Vec4.t) : color_matrix_node_t =
  let child = child#as_render_node in
  let obj_ = Raw.Color_matrix_node.new_ child color_matrix color_offset in
  new color_matrix_node obj_
