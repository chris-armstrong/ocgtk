class type text_node_t = object
  inherit Render_node.render_node_t

  (** {2:methods Methods} *)

  method get_color : unit -> Ocgdk.Raw.Rgb_a.t
  (** Retrieves the color used by the text [node].

      The value returned by this function will not be correct if the render node
      was created for a non-sRGB color. *)

  method get_font : unit -> Ocpango.Font.font_t
  (** Returns the font used by the text [node]. *)

  method get_glyphs : unit -> Ocpango.Raw.Glyph_info.t array
  (** Retrieves the glyph information in the [node]. *)

  method get_num_glyphs : unit -> int
  (** Retrieves the number of glyphs in the text node. *)

  method get_offset : unit -> Ocgraphene.Raw.Point.t
  (** Retrieves the offset applied to the text. *)

  method has_color_glyphs : unit -> bool
  (** Checks whether the text [node] has color glyphs. *)

  (** {2:conversions Conversions} *)

  method as_text_node : Raw.Text_node.t
end

(* High-level class for TextNode *)
class text_node (obj : Raw.Text_node.t) : text_node_t =
  object (self)
    inherit Render_node.render_node (obj :> Raw.Render_node.t)

    method get_color : unit -> Ocgdk.Raw.Rgb_a.t =
      fun () -> Raw.Text_node.get_color obj

    method get_font : unit -> Ocpango.Font.font_t =
      fun () -> new Ocpango.Font.font (Raw.Text_node.get_font obj)

    method get_glyphs : unit -> Ocpango.Raw.Glyph_info.t array =
      fun () -> Raw.Text_node.get_glyphs obj

    method get_num_glyphs : unit -> int =
      fun () -> Raw.Text_node.get_num_glyphs obj

    method get_offset : unit -> Ocgraphene.Raw.Point.t =
      fun () -> Raw.Text_node.get_offset obj

    method has_color_glyphs : unit -> bool =
      fun () -> Raw.Text_node.has_color_glyphs obj

    method as_text_node = obj
  end

let new_ (font : Ocpango.Font.font_t) (glyphs : Ocpango.Raw.Glyph_string.t)
    (color : Ocgdk.Raw.Rgb_a.t) (offset : Ocgraphene.Raw.Point.t) : text_node_t
    =
  let font = font#as_font in
  let obj_ = Raw.Text_node.new_ font glyphs color offset in
  new text_node obj_
