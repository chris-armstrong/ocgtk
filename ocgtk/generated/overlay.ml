class type overlay_t = object
  inherit Widget.widget_t

  (** {2:signals Signals} *)

  method on_get_child_position :
    ?after:bool ->
    callback:(widget:Widget.widget_t -> Ocgdk.Raw.Rectangle.t option) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted to determine the position and size of any overlay child widgets.

      A handler for this signal should fill [allocation] with the desired
      position and size for [widget], relative to the 'main' child of [overlay].

      The default handler for this signal uses the [widget]'s halign and valign
      properties to determine the position and gives the widget its natural size
      (except that an alignment of [GTK_ALIGN_FILL] will cause the overlay to be
      full-width/height). If the main child is a [GtkScrolledWindow], the
      overlays are placed relative to its contents.

      The handler returns the value of [allocation], or [None] where a C handler
      returns [FALSE]. *)

  (** {2:methods Methods} *)

  method add_overlay : Widget.widget_t -> unit
  (** Adds [widget] to [overlay].

      The widget will be stacked on top of the main widget added with
      [Gtk.Overlay.set_child].

      The position at which [widget] is placed is determined from its
      [Gtk.Widget:halign] and [Gtk.Widget:valign] properties. *)

  method get_child : unit -> Widget.widget_t option
  (** Gets the child widget of [overlay]. *)

  method get_clip_overlay : Widget.widget_t -> bool
  (** Gets whether [widget] should be clipped within the parent. *)

  method get_measure_overlay : Widget.widget_t -> bool
  (** Gets whether [widget]'s size is included in the measurement of [overlay].
  *)

  method remove_overlay : Widget.widget_t -> unit
  (** Removes an overlay that was added with [gtk_overlay_add_overlay ()]. *)

  method set_child : Widget.widget_t option -> unit
  (** Sets the child widget of [overlay]. *)

  method set_clip_overlay : Widget.widget_t -> bool -> unit
  (** Sets whether [widget] should be clipped within the parent. *)

  method set_measure_overlay : Widget.widget_t -> bool -> unit
  (** Sets whether [widget] is included in the measured size of [overlay].

      The overlay will request the size of the largest child that has this
      property set to [true]. Children who are not included may be drawn outside
      of [overlay]'s allocation if they are too large. *)

  (** {2:conversions Conversions} *)

  method as_overlay : Raw.Overlay.t
end

(* High-level class for Overlay *)
class overlay (obj : Raw.Overlay.t) : overlay_t =
  object (self)
    inherit Widget.widget (obj :> Raw.Widget.t)

    method on_get_child_position ?(after = false) ~callback () =
      Raw.Overlay.on_get_child_position ~after self#as_overlay
        ~callback:(fun ~widget -> callback ~widget:(new Widget.widget widget))

    method add_overlay : Widget.widget_t -> unit =
      fun widget ->
        let widget = widget#as_widget in
        Raw.Overlay.add_overlay obj widget

    method get_child : unit -> Widget.widget_t option =
      fun () ->
        Option.map
          (fun ret -> new Widget.widget ret)
          (Raw.Overlay.get_child obj)

    method get_clip_overlay : Widget.widget_t -> bool =
      fun widget ->
        let widget = widget#as_widget in
        Raw.Overlay.get_clip_overlay obj widget

    method get_measure_overlay : Widget.widget_t -> bool =
      fun widget ->
        let widget = widget#as_widget in
        Raw.Overlay.get_measure_overlay obj widget

    method remove_overlay : Widget.widget_t -> unit =
      fun widget ->
        let widget = widget#as_widget in
        Raw.Overlay.remove_overlay obj widget

    method set_child : Widget.widget_t option -> unit =
      fun child ->
        let child = Option.map (fun c -> c#as_widget) child in
        Raw.Overlay.set_child obj child

    method set_clip_overlay : Widget.widget_t -> bool -> unit =
      fun widget clip_overlay ->
        let widget = widget#as_widget in
        Raw.Overlay.set_clip_overlay obj widget clip_overlay

    method set_measure_overlay : Widget.widget_t -> bool -> unit =
      fun widget measure ->
        let widget = widget#as_widget in
        Raw.Overlay.set_measure_overlay obj widget measure

    method as_overlay = obj
  end

let new_ () : overlay_t = new overlay (Raw.Overlay.new_ ())
