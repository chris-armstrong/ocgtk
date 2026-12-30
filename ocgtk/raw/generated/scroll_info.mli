(* GENERATED CODE - DO NOT EDIT *)
(* ScrollInfo: ScrollInfo *)

(** Provides detailed information on how a scroll operation should be performed.

    Scrolling functions usually allow passing a [None] scroll info which will
    cause the default values to be used and just scroll the element into view.

    Layer 2 code can use {!Ocgtk.Scroll_info}, with the same [t]. *)

type t = [ `gtk_scroll_info ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gtk_scroll_info_get_type"

external new_ : unit -> t = "ml_gtk_scroll_info_new"
(** Creates a new scroll info for scrolling an element into view. *)

(* Methods *)

external set_enable_vertical : t -> bool -> unit
  = "ml_gtk_scroll_info_set_enable_vertical"
(** Turns vertical scrolling on or off. *)

external set_enable_horizontal : t -> bool -> unit
  = "ml_gtk_scroll_info_set_enable_horizontal"
(** Turns horizontal scrolling on or off. *)

external ref : t -> t = "ml_gtk_scroll_info_ref"
(** Increases the reference count of a [GtkScrollInfo] by one. *)

external get_enable_vertical : t -> bool
  = "ml_gtk_scroll_info_get_enable_vertical"
(** Checks if vertical scrolling is enabled. *)

external get_enable_horizontal : t -> bool
  = "ml_gtk_scroll_info_get_enable_horizontal"
(** Checks if horizontal scrolling is enabled. *)
