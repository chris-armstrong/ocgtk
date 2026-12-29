(* GENERATED CODE - DO NOT EDIT *)

(** Contains information that is necessary to present a sovereign window on
    screen.

    The [GdkToplevelLayout] struct is necessary for using
    {{!Ocgdk.Toplevel.class-type-toplevel_t.method-present}[Gdk.Toplevel.present]}.

    Toplevel surfaces are sovereign windows that can be presented to the user in
    various states (maximized, on all workspaces, etc).

    The same type and functions as {!Ocgdk.Raw.Toplevel_layout}, except that
    objects are passed and returned as layer 2 objects. *)

type t = Raw.Toplevel_layout.t

external gtype : unit -> Gobject.Type.t = "ml_gdk_toplevel_layout_get_type"

external new_ : unit -> t = "ml_gdk_toplevel_layout_new"
(** Create a toplevel layout description.

    Used together with
    {{!Ocgdk.Toplevel.class-type-toplevel_t.method-present}[Gdk.Toplevel.present]}
    to describe how a toplevel surface should be placed and behave on-screen.

    The size is in ”application pixels”, not ”device pixels” (see
    {{!Ocgdk.Surface.class-type-surface_t.method-get_scale}[Gdk.Surface.get_scale]}).
*)

external set_resizable : t -> bool -> unit
  = "ml_gdk_toplevel_layout_set_resizable"
(** Sets whether the layout should allow the user to resize the surface after it
    has been presented. *)

external set_maximized : t -> bool -> unit
  = "ml_gdk_toplevel_layout_set_maximized"
(** Sets whether the layout should cause the surface to be maximized when
    presented. *)

val set_fullscreen : t -> bool -> Monitor.monitor_t option -> unit
(** Sets whether the layout should cause the surface to be fullscreen when
    presented. *)

external ref : t -> t = "ml_gdk_toplevel_layout_ref"
(** Increases the reference count of [layout]. *)

external get_resizable : t -> bool = "ml_gdk_toplevel_layout_get_resizable"
(** Returns whether the layout should allow the user to resize the surface. *)

external get_maximized : t -> bool * bool
  = "ml_gdk_toplevel_layout_get_maximized"
(** If the layout specifies whether to the toplevel should go maximized, the
    value pointed to by [maximized] is set to true if it should go maximized, or
    false, if it should go unmaximized. *)

val get_fullscreen_monitor : t -> Monitor.monitor_t option
(** Returns the monitor that the layout is fullscreening the surface on. *)

external get_fullscreen : t -> bool * bool
  = "ml_gdk_toplevel_layout_get_fullscreen"
(** If the layout specifies whether to the toplevel should go fullscreen, the
    value pointed to by [fullscreen] is set to true if it should go fullscreen,
    or false, if it should go unfullscreen. *)

external equal : t -> t -> bool = "ml_gdk_toplevel_layout_equal"
(** Check whether [layout] and [other] has identical layout properties. *)
