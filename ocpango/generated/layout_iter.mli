(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoLayoutIter] can be used to iterate over the visual extents of a
    [PangoLayout].

    To obtain a [PangoLayoutIter], use
    {{!Ocpango.Layout.class-type-layout_t.method-get_iter}[Pango.Layout.get_iter]}.

    The [PangoLayoutIter] structure is opaque, and has no user-visible fields.

    The same type and functions as {!Ocpango.Raw.Layout_iter}, except that
    objects are passed and returned as layer 2 objects. *)

type t = Raw.Layout_iter.t

external gtype : unit -> Gobject.Type.t = "ml_pango_layout_iter_get_type"

external next_run : t -> bool = "ml_pango_layout_iter_next_run"
(** Moves [iter] forward to the next run in visual order.

    If [iter] was already at the end of the layout, returns [false]. *)

external next_line : t -> bool = "ml_pango_layout_iter_next_line"
(** Moves [iter] forward to the start of the next line.

    If [iter] is already on the last line, returns [false]. *)

external next_cluster : t -> bool = "ml_pango_layout_iter_next_cluster"
(** Moves [iter] forward to the next cluster in visual order.

    If [iter] was already at the end of the layout, returns [false]. *)

external next_char : t -> bool = "ml_pango_layout_iter_next_char"
(** Moves [iter] forward to the next character in visual order.

    If [iter] was already at the end of the layout, returns [false]. *)

external get_run_extents : t -> Raw.Rectangle.t * Raw.Rectangle.t
  = "ml_pango_layout_iter_get_run_extents"
(** Gets the extents of the current run in layout coordinates.

    Layout coordinates have the origin at the top left of the entire layout. *)

external get_run_baseline : t -> int = "ml_pango_layout_iter_get_run_baseline"
(** Gets the Y position of the current run's baseline, in layout coordinates.

    Layout coordinates have the origin at the top left of the entire layout.

    The run baseline can be different from the line baseline, for example due to
    superscript or subscript positioning. *)

external get_line_yrange : t -> int * int
  = "ml_pango_layout_iter_get_line_yrange"
(** Divides the vertical space in the [PangoLayout] being iterated over between
    the lines in the layout, and returns the space belonging to the current
    line.

    A line's range includes the line's logical extents. plus half of the spacing
    above and below the line, if
    {{!Ocpango.Layout.class-type-layout_t.method-set_spacing}[Pango.Layout.set_spacing]}
    has been called to set layout spacing. The Y positions are in layout
    coordinates (origin at top left of the entire layout).

    Note: Since 1.44, Pango uses line heights for placing lines, and there may
    be gaps between the ranges returned by this function. *)

external get_line_readonly : t -> Raw.Layout_line.t option
  = "ml_pango_layout_iter_get_line_readonly"
(** Gets the current line for read-only access.

    This is a faster alternative to
    {{!Ocpango.Layout_iter.val-get_line}[Pango.LayoutIter.get_line]}, but the
    user is not expected to modify the contents of the line (glyphs, glyph
    widths, etc.).

    The result holds on to what it needs, so OCaml code doesn't have to keep the
    value it came from. *)

external get_line_extents : t -> Raw.Rectangle.t * Raw.Rectangle.t
  = "ml_pango_layout_iter_get_line_extents"
(** Obtains the extents of the current line.

    Extents are in layout coordinates (origin is the top-left corner of the
    entire [PangoLayout]). Thus the extents returned by this function will be
    the same width/height but not at the same x/y as the extents returned from
    {{!Ocpango.Layout_line.val-get_extents}[Pango.LayoutLine.get_extents]}. *)

external get_line : t -> Raw.Layout_line.t option
  = "ml_pango_layout_iter_get_line"
(** Gets the current line.

    Use the faster
    {{!Ocpango.Layout_iter.val-get_line_readonly}[Pango.LayoutIter.get_line_readonly]}
    if you do not plan to modify the contents of the line (glyphs, glyph widths,
    etc.).

    The result holds on to what it needs, so OCaml code doesn't have to keep the
    value it came from. *)

external get_layout_extents : t -> Raw.Rectangle.t * Raw.Rectangle.t
  = "ml_pango_layout_iter_get_layout_extents"
(** Obtains the extents of the [PangoLayout] being iterated over. *)

val get_layout : t -> Layout.layout_t option
(** Gets the layout associated with a [PangoLayoutIter]. *)

external get_index : t -> int = "ml_pango_layout_iter_get_index"
(** Gets the current byte index.

    Note that iterating forward by char moves in visual order, not logical
    order, so indexes may not be sequential. Also, the index may be equal to the
    length of the text in the layout, if on the [None] run (see
    [Pango.LayoutIter.get_run]). *)

external get_cluster_extents : t -> Raw.Rectangle.t * Raw.Rectangle.t
  = "ml_pango_layout_iter_get_cluster_extents"
(** Gets the extents of the current cluster, in layout coordinates.

    Layout coordinates have the origin at the top left of the entire layout. *)

external get_char_extents : t -> Raw.Rectangle.t
  = "ml_pango_layout_iter_get_char_extents"
(** Gets the extents of the current character, in layout coordinates.

    Layout coordinates have the origin at the top left of the entire layout.

    Only logical extents can sensibly be obtained for characters; ink extents
    make sense only down to the level of clusters. *)

external get_baseline : t -> int = "ml_pango_layout_iter_get_baseline"
(** Gets the Y position of the current line's baseline, in layout coordinates.

    Layout coordinates have the origin at the top left of the entire layout. *)

external at_last_line : t -> bool = "ml_pango_layout_iter_at_last_line"
(** Determines whether [iter] is on the last line of the layout. *)
