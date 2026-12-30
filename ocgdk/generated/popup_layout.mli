(* GENERATED CODE - DO NOT EDIT *)

(** Contains information that is necessary position a
    {{!Ocgdk.Popup.class-type-popup_t}[Gdk.Popup]} relative to its parent.

    The positioning requires a negotiation with the windowing system, since it
    depends on external constraints, such as the position of the parent surface,
    and the screen dimensions.

    The basic ingredients are a rectangle on the parent surface, and the anchor
    on both that rectangle and the popup. The anchors specify a side or corner
    to place next to each other.

    Popup anchors

    For cases where placing the anchors next to each other would make the popup
    extend offscreen, the layout includes some hints for how to resolve this
    problem. The hints may suggest to flip the anchor position to the other
    side, or to 'slide' the popup along a side, or to resize it.

    Flipping popups

    Sliding popups

    These hints may be combined.

    Ultimatively, it is up to the windowing system to determine the position and
    size of the popup. You can learn about the result by calling
    {{!Ocgdk.Popup.class-type-popup_t.method-get_position_x}[Gdk.Popup.get_position_x]},
    {{!Ocgdk.Popup.class-type-popup_t.method-get_position_y}[Gdk.Popup.get_position_y]},
    {{!Ocgdk.Popup.class-type-popup_t.method-get_rect_anchor}[Gdk.Popup.get_rect_anchor]}
    and
    {{!Ocgdk.Popup.class-type-popup_t.method-get_surface_anchor}[Gdk.Popup.get_surface_anchor]}
    after the popup has been presented. This can be used to adjust the
    rendering. For example, GtkPopover changes its arrow position accordingly.
    But you have to be careful avoid changing the size of the popover, or it has
    to be presented again.

    The same type and functions as {!Ocgdk.Raw.Popup_layout}. *)

include module type of struct
  include Raw.Popup_layout
end
