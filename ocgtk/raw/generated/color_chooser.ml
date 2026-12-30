(* GENERATED CODE - DO NOT EDIT *)
(* ColorChooser: ColorChooser *)

(** [GtkColorChooser] is an interface that is implemented by widgets for
    choosing colors.

    Depending on the situation, colors may be allowed to have alpha
    (translucency).

    In GTK, the main widgets that implement this interface are
    {{!Ocgtk.Raw.Color_chooser_widget}[Gtk.ColorChooserWidget]},
    {{!Ocgtk.Raw.Color_chooser_dialog}[Gtk.ColorChooserDialog]} and
    {{!Ocgtk.Raw.Color_button}[Gtk.ColorButton]}.

    The class built on this module is in {!Ocgtk.Color_chooser}. *)

type t = [ `color_chooser ] Gobject.obj

external gtype : unit -> Gobject.Type.t = "ml_gtk_color_chooser_get_type"

external from_gobject : 'a Gobject.obj -> t
  = "ml_gtk_color_chooser_from_gobject"

(* Methods *)

external set_use_alpha : t -> bool -> unit
  = "ml_gtk_color_chooser_set_use_alpha"
(** Sets whether or not the color chooser should use the alpha channel. *)

external set_rgba : t -> Ocgdk_raw.Rgb_a.t -> unit
  = "ml_gtk_color_chooser_set_rgba"
(** Sets the color. *)

external get_use_alpha : t -> bool = "ml_gtk_color_chooser_get_use_alpha"
(** Returns whether the color chooser shows the alpha channel. *)

external get_rgba : t -> Ocgdk_raw.Rgb_a.t = "ml_gtk_color_chooser_get_rgba"
(** Gets the currently-selected color. *)

external add_palette :
  t ->
  Ocgtk_enums.orientation ->
  int ->
  int ->
  Ocgdk_raw.Rgb_a.t array option ->
  unit = "ml_gtk_color_chooser_add_palette"
(** Adds a palette to the color chooser.

    If [orientation] is horizontal, the colors are grouped in rows, with
    [colors_per_line] colors in each row. If [horizontal] is [false], the colors
    are grouped in columns instead.

    The default color palette of
    {{!Ocgtk.Raw.Color_chooser_widget}[Gtk.ColorChooserWidget]} has 45 colors,
    organized in columns of 5 colors (this includes some grays).

    The layout of the color chooser widget works best when the palettes have
    9-10 columns.

    Calling this function for the first time has the side effect of removing the
    default color palette from the color chooser.

    If [colors] is [None], removes all previously added palettes. *)

(* Properties *)

let on_color_activated ?after obj ~callback =
  let closure =
    Gobject.Closure.create (fun argv ->
        let color =
          let v = Gobject.Closure.nth argv ~pos:1 in
          Ocgdk_raw.Rgb_a.of_value v
        in
        callback ~color)
  in
  Gobject.Signal.connect obj ~name:"color-activated" ~callback:closure
    ~after:(Option.value after ~default:false)
