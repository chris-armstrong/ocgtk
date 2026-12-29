class type repeat_node_t = object
  inherit Render_node.render_node_t

  (** {2:methods Methods} *)

  method get_child : unit -> Render_node.render_node_t
  (** Retrieves the child of [node]. *)

  method get_child_bounds : unit -> Ocgraphene.Raw.Rect.t
  (** Retrieves the bounding rectangle of the child of [node]. *)

  (** {2:conversions Conversions} *)

  method as_repeat_node : Raw.Repeat_node.t
end

(* High-level class for RepeatNode *)
class repeat_node (obj : Raw.Repeat_node.t) : repeat_node_t =
  object (self)
    inherit Render_node.render_node (obj :> Raw.Render_node.t)

    method get_child : unit -> Render_node.render_node_t =
      fun () -> new Render_node.render_node (Raw.Repeat_node.get_child obj)

    method get_child_bounds : unit -> Ocgraphene.Raw.Rect.t =
      fun () -> Raw.Repeat_node.get_child_bounds obj

    method as_repeat_node = obj
  end

let new_ (bounds : Ocgraphene.Raw.Rect.t) (child : Render_node.render_node_t)
    (child_bounds : Ocgraphene.Raw.Rect.t option) : repeat_node_t =
  let child = child#as_render_node in
  let obj_ = Raw.Repeat_node.new_ bounds child child_bounds in
  new repeat_node obj_
