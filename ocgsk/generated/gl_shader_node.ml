class type gl_shader_node_t = object
  inherit Render_node.render_node_t

  (** {2:methods Methods} *)

  method get_args : unit -> Glib_bytes.t
  (** Gets args for the node. *)

  method get_child : int -> Render_node.render_node_t
  (** Gets one of the children. *)

  method get_n_children : unit -> int
  (** Returns the number of children *)

  method get_shader : unit -> Gl_shader.gl_shader_t
  (** Gets shader code for the node. *)

  (** {2:conversions Conversions} *)

  method as_gl_shader_node : Raw.Gl_shader_node.t
end

(* High-level class for GLShaderNode *)
class gl_shader_node (obj : Raw.Gl_shader_node.t) : gl_shader_node_t =
  object (self)
    inherit Render_node.render_node (obj :> Raw.Render_node.t)

    method get_args : unit -> Glib_bytes.t =
      fun () -> Raw.Gl_shader_node.get_args obj

    method get_child : int -> Render_node.render_node_t =
      fun idx ->
        new Render_node.render_node (Raw.Gl_shader_node.get_child obj idx)

    method get_n_children : unit -> int =
      fun () -> Raw.Gl_shader_node.get_n_children obj

    method get_shader : unit -> Gl_shader.gl_shader_t =
      fun () -> new Gl_shader.gl_shader (Raw.Gl_shader_node.get_shader obj)

    method as_gl_shader_node = obj
  end

let new_ (shader : Gl_shader.gl_shader_t) (bounds : Ocgraphene.Raw.Rect.t)
    (args : Glib_bytes.t) (children : Render_node.render_node_t array option) :
    gl_shader_node_t =
  let shader = shader#as_gl_shader in
  let children = Option.map (Array.map (fun c -> c#as_render_node)) children in
  let obj_ = Raw.Gl_shader_node.new_ shader bounds args children in
  new gl_shader_node obj_
