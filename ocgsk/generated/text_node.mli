(** A render node drawing a set of glyphs.

    Its methods, signals and properties are on {!class-type-text_node_t}. Its
    constructors are under {!section-constructors}. The functions it is built on
    are in {!Ocgsk.Raw.Text_node}. *)

(** {1:class Class} *)

(** {b The methods, signals and properties of a [TextNode].}

    Inherits from:
    {{!Ocgsk.Render_node.class-type-render_node_t}Ocgsk.Render_node}

    A render node drawing a set of glyphs. *)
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

class text_node : Raw.Text_node.t -> text_node_t
(** Wraps a raw handle of {!Ocgsk.Raw.Text_node.t}. *)

(** {1:constructors Constructors} *)

val new_ :
  Ocpango.Font.font_t ->
  Ocpango.Raw.Glyph_string.t ->
  Ocgdk.Raw.Rgb_a.t ->
  Ocgraphene.Raw.Point.t ->
  text_node_t
(** Creates a render node that renders the given glyphs.

    Note that [color] may not be used if the font contains color glyphs. *)
