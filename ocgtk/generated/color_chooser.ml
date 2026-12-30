class type color_chooser_t = object
  (** {2:signals Signals} *)

  method on_color_activated :
    ?after:bool ->
    callback:(color:Ocgdk.Raw.Rgb_a.t -> unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted when a color is activated from the color chooser.

      This usually happens when the user clicks a color swatch, or a color is
      selected and the user presses one of the keys Space, Shift+Space, Return
      or Enter. *)

  (** {2:methods Methods} *)

  method add_palette :
    Enums.orientation -> int -> int -> Ocgdk.Raw.Rgb_a.t array option -> unit
  (** Adds a palette to the color chooser.

      If [orientation] is horizontal, the colors are grouped in rows, with
      [colors_per_line] colors in each row. If [horizontal] is [false], the
      colors are grouped in columns instead.

      The default color palette of [Gtk.ColorChooserWidget] has 45 colors,
      organized in columns of 5 colors (this includes some grays).

      The layout of the color chooser widget works best when the palettes have
      9-10 columns.

      Calling this function for the first time has the side effect of removing
      the default color palette from the color chooser.

      If [colors] is [None], removes all previously added palettes. *)

  method get_use_alpha : unit -> bool
  (** Returns whether the color chooser shows the alpha channel. *)

  method set_rgba : Ocgdk.Raw.Rgb_a.t -> unit
  (** Sets the color. *)

  method set_use_alpha : bool -> unit
  (** Sets whether or not the color chooser should use the alpha channel. *)

  (** {2:conversions Conversions} *)

  method as_color_chooser : Raw.Color_chooser.t
end

(* High-level class for ColorChooser *)
class color_chooser (obj : Raw.Color_chooser.t) : color_chooser_t =
  object (self)
    method on_color_activated ?(after = false) ~callback () =
      Raw.Color_chooser.on_color_activated ~after self#as_color_chooser
        ~callback

    method add_palette :
        Enums.orientation ->
        int ->
        int ->
        Ocgdk.Raw.Rgb_a.t array option ->
        unit =
      fun orientation colors_per_line n_colors colors ->
        Raw.Color_chooser.add_palette obj orientation colors_per_line n_colors
          colors

    method get_use_alpha : unit -> bool =
      fun () -> Raw.Color_chooser.get_use_alpha obj

    method set_rgba : Ocgdk.Raw.Rgb_a.t -> unit =
      fun color -> Raw.Color_chooser.set_rgba obj color

    method set_use_alpha : bool -> unit =
      fun use_alpha -> Raw.Color_chooser.set_use_alpha obj use_alpha

    method as_color_chooser = obj
  end
