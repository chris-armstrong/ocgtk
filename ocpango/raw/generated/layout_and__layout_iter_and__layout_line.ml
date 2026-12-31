(* GENERATED CODE - DO NOT EDIT *)
(* Combined modules for cyclic dependencies *)

module rec Layout : sig
  type t = [ `layout | `object_ ] Gobject.obj

  external gtype : unit -> Gobject.Type.t = "ml_pango_layout_get_type"

  external new_ : Context_and__font_and__font_map_and__fontset.Context.t -> t
    = "ml_pango_layout_new"
  (** Create a new [PangoLayout] object with attributes initialized to default
      values for a particular [PangoContext]. *)

  (* Methods *)

  external xy_to_index : t -> int -> int -> bool * int * int
    = "ml_pango_layout_xy_to_index"
  (** Converts from X and Y position within a layout to the byte index to the
      character at that logical position.

      If the Y position is not inside the layout, the closest position is chosen
      (the position will be clamped inside the layout). If the X position is not
      within the layout, then the start or the end of the line is chosen as
      described for
      {{!Ocpango.Raw.Layout_line.val-x_to_index}[Pango.LayoutLine.x_to_index]}.
      If either the X or Y positions were not inside the layout, then the
      function returns [false]; on an exact hit, it returns [true]. *)

  external write_to_file :
    t -> Ocpango_enums.layoutserializeflags -> string -> (bool, GError.t) result
    = "ml_pango_layout_write_to_file"
  (** A convenience method to serialize a layout to a file.

      It is equivalent to calling
      {{!Ocpango.Raw.Layout.val-serialize}[Pango.Layout.serialize]} followed by
      [GLib.file_set_contents].

      See those two functions for details on the arguments.

      It is mostly intended for use inside a debugger to quickly dump a layout
      to a file for later inspection. *)

  external set_wrap : t -> Ocpango_enums.wrapmode -> unit
    = "ml_pango_layout_set_wrap"
  (** Sets the wrap mode.

      The wrap mode only has effect if a width is set on the layout with
      {{!Ocpango.Raw.Layout.val-set_width}[Pango.Layout.set_width]}. To turn off
      wrapping, set the width to -1.

      The default value is
      {{!Ocpango.Enums.type-wrapmode.constructor-WORD}[PANGO_WRAP_WORD]}. *)

  external set_width : t -> int -> unit = "ml_pango_layout_set_width"
  (** Sets the width to which the lines of the [PangoLayout] should wrap or get
      ellipsized.

      The default value is -1: no width set. *)

  external set_text : t -> string -> unit = "ml_pango_layout_set_text"
  (** Sets the text of the layout.

      This function validates [text] and renders invalid UTF-8 with a
      placeholder glyph.

      Note that if you have used
      {{!Ocpango.Raw.Layout.val-set_markup}[Pango.Layout.set_markup]} or
      {{!Ocpango.Raw.Layout.val-set_markup_with_accel}[Pango.Layout.set_markup_with_accel]}
      on [layout] before, you may want to call
      {{!Ocpango.Raw.Layout.val-set_attributes}[Pango.Layout.set_attributes]} to
      clear the attributes set on the layout from the markup as this function
      does not clear attributes. *)

  external set_tabs : t -> Tab_array.t option -> unit
    = "ml_pango_layout_set_tabs"
  (** Sets the tabs to use for [layout], overriding the default tabs.

      [PangoLayout] will place content at the next tab position whenever it
      meets a Tab character (U+0009).

      By default, tabs are every 8 spaces. If [tabs] is [None], the default tabs
      are reinstated. [tabs] is copied into the layout; you must free your copy
      of [tabs] yourself.

      Note that tabs and justification conflict with each other: Justification
      will move content away from its tab-aligned positions. The same is true
      for alignments other than
      {{!Ocpango.Enums.type-alignment.constructor-LEFT}[PANGO_ALIGN_LEFT]}. *)

  external set_spacing : t -> int -> unit = "ml_pango_layout_set_spacing"
  (** Sets the amount of spacing in Pango units between the lines of the layout.

      When placing lines with spacing, Pango arranges things so that

      line2.top = line1.bottom + spacing

      The default value is 0.

      Note: Since 1.44, Pango is using the line height (as determined by the
      font) for placing lines when the line spacing factor is set to a non-zero
      value with
      {{!Ocpango.Raw.Layout.val-set_line_spacing}[Pango.Layout.set_line_spacing]}.
      In that case, the [spacing] set with this function is ignored.

      Note: for semantics that are closer to the CSS line-height property, see
      [Pango.attr_line_height_new]. *)

  external set_single_paragraph_mode : t -> bool -> unit
    = "ml_pango_layout_set_single_paragraph_mode"
  (** Sets the single paragraph mode of [layout].

      If [setting] is [true], do not treat newlines and similar characters as
      paragraph separators; instead, keep all text in a single paragraph, and
      display a glyph for paragraph separator characters. Used when you want to
      allow editing of newlines on a single text line.

      The default value is [false]. *)

  external set_markup_with_accel : t -> string -> int -> int
    = "ml_pango_layout_set_markup_with_accel"
  (** Sets the layout text and attribute list from marked-up text.

      See Pango Markup).

      Replaces the current text and attribute list.

      If [accel_marker] is nonzero, the given character will mark the character
      following it as an accelerator. For example, [accel_marker] might be an
      ampersand or underscore. All characters marked as an accelerator will
      receive a
      {{!Ocpango.Enums.type-underline.constructor-LOW}[PANGO_UNDERLINE_LOW]}
      attribute, and the first character so marked will be returned in
      [accel_char]. Two [accel_marker] characters following each other produce a
      single literal [accel_marker] character. *)

  external set_markup : t -> string -> unit = "ml_pango_layout_set_markup"
  (** Sets the layout text and attribute list from marked-up text.

      See Pango Markup).

      Replaces the current text and attribute list.

      This is the same as
      {{!Ocpango.Raw.Layout.val-set_markup_with_accel}[Pango.Layout.set_markup_with_accel]},
      but the markup text isn't scanned for accelerators. *)

  external set_line_spacing : t -> float -> unit
    = "ml_pango_layout_set_line_spacing"
  (** Sets a factor for line spacing.

      Typical values are: 0, 1, 1.5, 2. The default values is 0.

      If [factor] is non-zero, lines are placed so that

      baseline2 = baseline1 + factor * height2

      where height2 is the line height of the second line (as determined by the
      font(s)). In this case, the spacing set with
      {{!Ocpango.Raw.Layout.val-set_spacing}[Pango.Layout.set_spacing]} is
      ignored.

      If [factor] is zero (the default), spacing is applied as before.

      Note: for semantics that are closer to the CSS line-height property, see
      [Pango.attr_line_height_new]. *)

  external set_justify_last_line : t -> bool -> unit
    = "ml_pango_layout_set_justify_last_line"
  (** Sets whether the last line should be stretched to fill the entire width of
      the layout.

      This only has an effect if
      {{!Ocpango.Raw.Layout.val-set_justify}[Pango.Layout.set_justify]} has been
      called as well.

      The default value is [false]. *)

  external set_justify : t -> bool -> unit = "ml_pango_layout_set_justify"
  (** Sets whether each complete line should be stretched to fill the entire
      width of the layout.

      Stretching is typically done by adding whitespace, but for some scripts
      (such as Arabic), the justification may be done in more complex ways, like
      extending the characters.

      Note that this setting is not implemented and so is ignored in Pango older
      than 1.18.

      Note that tabs and justification conflict with each other: Justification
      will move content away from its tab-aligned positions.

      The default value is [false].

      Also see
      {{!Ocpango.Raw.Layout.val-set_justify_last_line}[Pango.Layout.set_justify_last_line]}.
  *)

  external set_indent : t -> int -> unit = "ml_pango_layout_set_indent"
  (** Sets the width in Pango units to indent each paragraph.

      A negative value of [indent] will produce a hanging indentation. That is,
      the first line will have the full width, and subsequent lines will be
      indented by the absolute value of [indent].

      The indent setting is ignored if layout alignment is set to
      {{!Ocpango.Enums.type-alignment.constructor-CENTER}[PANGO_ALIGN_CENTER]}.

      The default value is 0. *)

  external set_height : t -> int -> unit = "ml_pango_layout_set_height"
  (** Sets the height to which the [PangoLayout] should be ellipsized at.

      There are two different behaviors, based on whether [height] is positive
      or negative.

      If [height] is positive, it will be the maximum height of the layout. Only
      lines would be shown that would fit, and if there is any text omitted, an
      ellipsis added. At least one line is included in each paragraph regardless
      of how small the height value is. A value of zero will render exactly one
      line for the entire layout.

      If [height] is negative, it will be the (negative of) maximum number of
      lines per paragraph. That is, the total number of lines shown may well be
      more than this value if the layout contains multiple paragraphs of text.
      The default value of -1 means that the first line of each paragraph is
      ellipsized. This behavior may be changed in the future to act per layout
      instead of per paragraph. File a bug against pango at
      {{:https://gitlab.gnome.org/gnome/pango}https://gitlab.gnome.org/gnome/pango}
      if your code relies on this behavior.

      Height setting only has effect if a positive width is set on [layout] and
      ellipsization mode of [layout] is not
      {{!Ocpango.Enums.type-ellipsizemode.constructor-NONE}[PANGO_ELLIPSIZE_NONE]}.
      The behavior is undefined if a height other than -1 is set and
      ellipsization mode is set to
      {{!Ocpango.Enums.type-ellipsizemode.constructor-NONE}[PANGO_ELLIPSIZE_NONE]},
      and may change in the future. *)

  external set_font_description : t -> Font_description.t option -> unit
    = "ml_pango_layout_set_font_description"
  (** Sets the default font description for the layout.

      If no font description is set on the layout, the font description from the
      layout's context is used. *)

  external set_ellipsize : t -> Ocpango_enums.ellipsizemode -> unit
    = "ml_pango_layout_set_ellipsize"
  (** Sets the type of ellipsization being performed for [layout].

      Depending on the ellipsization mode [ellipsize] text is removed from the
      start, middle, or end of text so they fit within the width and height of
      layout set with
      {{!Ocpango.Raw.Layout.val-set_width}[Pango.Layout.set_width]} and
      {{!Ocpango.Raw.Layout.val-set_height}[Pango.Layout.set_height]}.

      If the layout contains characters such as newlines that force it to be
      layed out in multiple paragraphs, then whether each paragraph is
      ellipsized separately or the entire layout is ellipsized as a whole
      depends on the set height of the layout.

      The default value is
      {{!Ocpango.Enums.type-ellipsizemode.constructor-NONE}[PANGO_ELLIPSIZE_NONE]}.

      See {{!Ocpango.Raw.Layout.val-set_height}[Pango.Layout.set_height]} for
      details. *)

  external set_auto_dir : t -> bool -> unit = "ml_pango_layout_set_auto_dir"
  (** Sets whether to calculate the base direction for the layout according to
      its contents.

      When this flag is on (the default), then paragraphs in [layout] that begin
      with strong right-to-left characters (Arabic and Hebrew principally), will
      have right-to-left layout, paragraphs with letters from other scripts will
      have left-to-right layout. Paragraphs with only neutral characters get
      their direction from the surrounding paragraphs.

      When [false], the choice between left-to-right and right-to-left layout is
      done according to the base direction of the layout's [PangoContext]. (See
      {{!Ocpango.Raw.Context.val-set_base_dir}[Pango.Context.set_base_dir]}).

      When the auto-computed direction of a paragraph differs from the base
      direction of the context, the interpretation of
      {{!Ocpango.Enums.type-alignment.constructor-LEFT}[PANGO_ALIGN_LEFT]} and
      {{!Ocpango.Enums.type-alignment.constructor-RIGHT}[PANGO_ALIGN_RIGHT]} are
      swapped. *)

  external set_attributes : t -> Attr_list.t option -> unit
    = "ml_pango_layout_set_attributes"
  (** Sets the text attributes for a layout object.

      References [attrs], so the caller can unref its reference. *)

  external set_alignment : t -> Ocpango_enums.alignment -> unit
    = "ml_pango_layout_set_alignment"
  (** Sets the alignment for the layout: how partial lines are positioned within
      the horizontal space available.

      The default alignment is
      {{!Ocpango.Enums.type-alignment.constructor-LEFT}[PANGO_ALIGN_LEFT]}. *)

  external serialize : t -> Ocpango_enums.layoutserializeflags -> Glib_bytes.t
    = "ml_pango_layout_serialize"
  (** Serializes the [layout] for later deserialization via
      [Pango.Layout.deserialize].

      There are no guarantees about the format of the output across different
      versions of Pango and [Pango.Layout.deserialize] will reject data that it
      cannot parse.

      The intended use of this function is testing, benchmarking and debugging.
      The format is not meant as a permanent storage format. *)

  external move_cursor_visually : t -> bool -> int -> int -> int -> int * int
    = "ml_pango_layout_move_cursor_visually"
  (** Computes a new cursor position from an old position and a direction.

      If [direction] is positive, then the new position will cause the strong or
      weak cursor to be displayed one position to right of where it was with the
      old cursor position. If [direction] is negative, it will be moved to the
      left.

      In the presence of bidirectional text, the correspondence between logical
      and visual order will depend on the direction of the current run, and
      there may be jumps when the cursor is moved off of the end of a run.

      Motion here is in cursor positions, not in characters, so a single call to
      this function may move the cursor over multiple characters when multiple
      characters combine to form a single grapheme. *)

  external is_wrapped : t -> bool = "ml_pango_layout_is_wrapped"
  (** Queries whether the layout had to wrap any paragraphs.

      This returns [true] if a positive width is set on [layout], and there are
      paragraphs exceeding the layout width that have to be wrapped. *)

  external is_ellipsized : t -> bool = "ml_pango_layout_is_ellipsized"
  (** Queries whether the layout had to ellipsize any paragraphs.

      This returns [true] if the ellipsization mode for [layout] is not
      {{!Ocpango.Enums.type-ellipsizemode.constructor-NONE}[PANGO_ELLIPSIZE_NONE]},
      a positive width is set on [layout], and there are paragraphs exceeding
      that width that have to be ellipsized. *)

  external index_to_pos : t -> int -> Rectangle.t
    = "ml_pango_layout_index_to_pos"
  (** Converts from an index within a [PangoLayout] to the onscreen position
      corresponding to the grapheme at that index.

      The returns is represented as rectangle. Note that [pos->x] is always the
      leading edge of the grapheme and [pos->x + pos->width] the trailing edge
      of the grapheme. If the directionality of the grapheme is right-to-left,
      then [pos->width] will be negative. *)

  external index_to_line_x : t -> int -> bool -> int * int
    = "ml_pango_layout_index_to_line_x"
  (** Converts from byte [index_] within the [layout] to line and X position.

      The X position is measured from the left edge of the line. *)

  external get_wrap : t -> Ocpango_enums.wrapmode = "ml_pango_layout_get_wrap"
  (** Gets the wrap mode for the layout.

      Use {{!Ocpango.Raw.Layout.val-is_wrapped}[Pango.Layout.is_wrapped]} to
      query whether any paragraphs were actually wrapped. *)

  external get_width : t -> int = "ml_pango_layout_get_width"
  (** Gets the width to which the lines of the [PangoLayout] should wrap. *)

  external get_unknown_glyphs_count : t -> int
    = "ml_pango_layout_get_unknown_glyphs_count"
  (** Counts the number of unknown glyphs in [layout].

      This function can be used to determine if there are any fonts available to
      render all characters in a certain string, or when used in combination
      with
      {{!Ocpango.Enums.type-attrtype.constructor-FALLBACK}[PANGO_ATTR_FALLBACK]},
      to check if a certain font supports all the characters in the string. *)

  external get_text : t -> string = "ml_pango_layout_get_text"
  (** Gets the text in the layout.

      The returned text should not be freed or modified. *)

  external get_tabs : t -> Tab_array.t option = "ml_pango_layout_get_tabs"
  (** Gets the current [PangoTabArray] used by this layout.

      If no [PangoTabArray] has been set, then the default tabs are in use and
      [None] is returned. Default tabs are every 8 spaces.

      The return value should be freed with [Pango.TabArray.free]. *)

  external get_spacing : t -> int = "ml_pango_layout_get_spacing"
  (** Gets the amount of spacing between the lines of the layout. *)

  external get_size : t -> int * int = "ml_pango_layout_get_size"
  (** Determines the logical width and height of a [PangoLayout] in Pango units.

      This is simply a convenience function around
      {{!Ocpango.Raw.Layout.val-get_extents}[Pango.Layout.get_extents]}. *)

  external get_single_paragraph_mode : t -> bool
    = "ml_pango_layout_get_single_paragraph_mode"
  (** Obtains whether [layout] is in single paragraph mode.

      See
      {{!Ocpango.Raw.Layout.val-set_single_paragraph_mode}[Pango.Layout.set_single_paragraph_mode]}.
  *)

  external get_serial : t -> int = "ml_pango_layout_get_serial"
  [@@ocaml.doc
    "Returns the current serial number of [layout].\n\n\
    \  The serial number is initialized to an small number larger than zero\n\
    \  when a new layout is created and is increased whenever the layout is\n\
    \  changed using any of the setter functions, or the [PangoContext] it\n\
    \  uses has changed. The serial may wrap, but will never have the value 0.\n\
    \  Since it can wrap, never compare it with \"less than\", always use \
     \"not equals\".\n\n\
    \  This can be used to automatically detect changes to a [PangoLayout],\n\
    \  and is useful for example to decide whether a layout needs redrawing.\n\
    \  To force the serial to be increased, use\n\
    \  \
     {{!Ocpango.Raw.Layout.val-context_changed}[Pango.Layout.context_changed]}."]

  external get_pixel_size : t -> int * int = "ml_pango_layout_get_pixel_size"
  (** Determines the logical width and height of a [PangoLayout] in device
      units.

      {{!Ocpango.Raw.Layout.val-get_size}[Pango.Layout.get_size]} returns the
      width and height scaled by {{!Ocpango.Constants.scale}[PANGO_SCALE]}. This
      is simply a convenience function around
      {{!Ocpango.Raw.Layout.val-get_pixel_extents}[Pango.Layout.get_pixel_extents]}.
  *)

  external get_pixel_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_get_pixel_extents"
  (** Computes the logical and ink extents of [layout] in device units.

      This function just calls
      {{!Ocpango.Raw.Layout.val-get_extents}[Pango.Layout.get_extents]} followed
      by two [extents_to_pixels] calls, rounding [ink_rect] and [logical_rect]
      such that the rounded rectangles fully contain the unrounded one (that is,
      passes them as first argument to [Pango.extents_to_pixels]). *)

  external get_log_attrs_readonly : t -> Log_attr.t array
    = "ml_pango_layout_get_log_attrs_readonly"
  (** Retrieves an array of logical attributes for each character in the
      [layout].

      This is a faster alternative to
      {{!Ocpango.Raw.Layout.val-get_log_attrs}[Pango.Layout.get_log_attrs]}. The
      returned array is part of [layout] and must not be modified. Modifying the
      layout will invalidate the returned array.

      The number of attributes returned in [n_attrs] will be one more than the
      total number of characters in the layout, since there need to be
      attributes corresponding to both the position before the first character
      and the position after the last character. *)

  external get_log_attrs : t -> Log_attr.t array
    = "ml_pango_layout_get_log_attrs"
  (** Retrieves an array of logical attributes for each character in the
      [layout]. *)

  external get_lines_readonly : t -> Layout_line.t list
    = "ml_pango_layout_get_lines_readonly"
  (** Returns the lines of the [layout] as a list.

      This is a faster alternative to
      {{!Ocpango.Raw.Layout.val-get_lines}[Pango.Layout.get_lines]}, but the
      user is not expected to modify the contents of the lines (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_lines : t -> Layout_line.t list = "ml_pango_layout_get_lines"
  (** Returns the lines of the [layout] as a list.

      Use the faster
      {{!Ocpango.Raw.Layout.val-get_lines_readonly}[Pango.Layout.get_lines_readonly]}
      if you do not plan to modify the contents of the lines (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_line_spacing : t -> float = "ml_pango_layout_get_line_spacing"
  (** Gets the line spacing factor of [layout].

      See
      {{!Ocpango.Raw.Layout.val-set_line_spacing}[Pango.Layout.set_line_spacing]}.
  *)

  external get_line_readonly : t -> int -> Layout_line.t option
    = "ml_pango_layout_get_line_readonly"
  (** Retrieves a particular line from a [PangoLayout].

      This is a faster alternative to
      {{!Ocpango.Raw.Layout.val-get_line}[Pango.Layout.get_line]}, but the user
      is not expected to modify the contents of the line (glyphs, glyph widths,
      etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_line_count : t -> int = "ml_pango_layout_get_line_count"
  (** Retrieves the count of lines for the [layout]. *)

  external get_line : t -> int -> Layout_line.t option
    = "ml_pango_layout_get_line"
  (** Retrieves a particular line from a [PangoLayout].

      Use the faster
      {{!Ocpango.Raw.Layout.val-get_line_readonly}[Pango.Layout.get_line_readonly]}
      if you do not plan to modify the contents of the line (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_justify_last_line : t -> bool
    = "ml_pango_layout_get_justify_last_line"
  (** Gets whether the last line should be stretched to fill the entire width of
      the layout. *)

  external get_justify : t -> bool = "ml_pango_layout_get_justify"
  (** Gets whether each complete line should be stretched to fill the entire
      width of the layout. *)

  external get_iter : t -> Layout_iter.t = "ml_pango_layout_get_iter"
  (** Returns an iterator to iterate over the visual extents of the layout. *)

  external get_indent : t -> int = "ml_pango_layout_get_indent"
  (** Gets the paragraph indent width in Pango units.

      A negative value indicates a hanging indentation. *)

  external get_height : t -> int = "ml_pango_layout_get_height"
  (** Gets the height of layout used for ellipsization.

      See {{!Ocpango.Raw.Layout.val-set_height}[Pango.Layout.set_height]} for
      details. *)

  external get_font_description : t -> Font_description.t option
    = "ml_pango_layout_get_font_description"
  (** Gets the font description for the layout, if any. *)

  external get_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_get_extents"
  (** Computes the logical and ink extents of [layout].

      Logical extents are usually what you want for positioning things. Note
      that both extents may have non-zero x and y. You may want to use those to
      offset where you render the layout. Not doing that is a very typical bug
      that shows up as right-to-left layouts not being correctly positioned in a
      layout with a set width.

      The extents are given in layout coordinates and in Pango units; layout
      coordinates begin at the top left corner of the layout. *)

  external get_ellipsize : t -> Ocpango_enums.ellipsizemode
    = "ml_pango_layout_get_ellipsize"
  (** Gets the type of ellipsization being performed for [layout].

      See {{!Ocpango.Raw.Layout.val-set_ellipsize}[Pango.Layout.set_ellipsize]}.

      Use {{!Ocpango.Raw.Layout.val-is_ellipsized}[Pango.Layout.is_ellipsized]}
      to query whether any paragraphs were actually ellipsized. *)

  external get_direction : t -> int -> Ocpango_enums.direction
    = "ml_pango_layout_get_direction"
  (** Gets the text direction at the given character position in [layout]. *)

  external get_cursor_pos : t -> int -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_get_cursor_pos"
  (** Given an index within a layout, determines the positions that of the
      strong and weak cursors if the insertion point is at that index.

      The position of each cursor is stored as a zero-width rectangle with the
      height of the run extents.

      Cursor positions

      The strong cursor location is the location where characters of the
      directionality equal to the base direction of the layout are inserted. The
      weak cursor location is the location where characters of the
      directionality opposite to the base direction of the layout are inserted.

      The following example shows text with both a strong and a weak cursor.

      Strong and weak cursors

      The strong cursor has a little arrow pointing to the right, the weak
      cursor to the left. Typing a 'c' in this situation will insert the
      character after the 'b', and typing another Hebrew character, like 'ג',
      will insert it at the end. *)

  external get_context :
    t -> Context_and__font_and__font_map_and__fontset.Context.t
    = "ml_pango_layout_get_context"
  (** Retrieves the [PangoContext] used for this layout. *)

  external get_character_count : t -> int
    = "ml_pango_layout_get_character_count"
  (** Returns the number of Unicode characters in the the text of [layout]. *)

  external get_caret_pos : t -> int -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_get_caret_pos"
  (** Given an index within a layout, determines the positions that of the
      strong and weak cursors if the insertion point is at that index.

      This is a variant of
      {{!Ocpango.Raw.Layout.val-get_cursor_pos}[Pango.Layout.get_cursor_pos]}
      that applies font metric information about caret slope and offset to the
      positions it returns.

      Caret metrics *)

  external get_baseline : t -> int = "ml_pango_layout_get_baseline"
  (** Gets the Y position of baseline of the first line in [layout]. *)

  external get_auto_dir : t -> bool = "ml_pango_layout_get_auto_dir"
  (** Gets whether to calculate the base direction for the layout according to
      its contents.

      See {{!Ocpango.Raw.Layout.val-set_auto_dir}[Pango.Layout.set_auto_dir]}.
  *)

  external get_attributes : t -> Attr_list.t option
    = "ml_pango_layout_get_attributes"
  (** Gets the attribute list for the layout, if any. *)

  external get_alignment : t -> Ocpango_enums.alignment
    = "ml_pango_layout_get_alignment"
  (** Gets the alignment for the layout: how partial lines are positioned within
      the horizontal space available. *)

  external copy : t -> t = "ml_pango_layout_copy"
  (** Creates a deep copy-by-value of the layout.

      The attribute list, tab array, and text from the original layout are all
      copied by value. *)

  external context_changed : t -> unit = "ml_pango_layout_context_changed"
  (** Forces recomputation of any state in the [PangoLayout] that might depend
      on the layout's context.

      This function should be called if you make changes to the context
      subsequent to creating the layout. *)
end = struct
  type t = [ `layout | `object_ ] Gobject.obj

  external gtype : unit -> Gobject.Type.t = "ml_pango_layout_get_type"

  external new_ : Context_and__font_and__font_map_and__fontset.Context.t -> t
    = "ml_pango_layout_new"
  (** Create a new [PangoLayout] object with attributes initialized to default
      values for a particular [PangoContext]. *)

  (* Methods *)

  external xy_to_index : t -> int -> int -> bool * int * int
    = "ml_pango_layout_xy_to_index"
  (** Converts from X and Y position within a layout to the byte index to the
      character at that logical position.

      If the Y position is not inside the layout, the closest position is chosen
      (the position will be clamped inside the layout). If the X position is not
      within the layout, then the start or the end of the line is chosen as
      described for
      {{!Ocpango.Raw.Layout_line.val-x_to_index}[Pango.LayoutLine.x_to_index]}.
      If either the X or Y positions were not inside the layout, then the
      function returns [false]; on an exact hit, it returns [true]. *)

  external write_to_file :
    t -> Ocpango_enums.layoutserializeflags -> string -> (bool, GError.t) result
    = "ml_pango_layout_write_to_file"
  (** A convenience method to serialize a layout to a file.

      It is equivalent to calling
      {{!Ocpango.Raw.Layout.val-serialize}[Pango.Layout.serialize]} followed by
      [GLib.file_set_contents].

      See those two functions for details on the arguments.

      It is mostly intended for use inside a debugger to quickly dump a layout
      to a file for later inspection. *)

  external set_wrap : t -> Ocpango_enums.wrapmode -> unit
    = "ml_pango_layout_set_wrap"
  (** Sets the wrap mode.

      The wrap mode only has effect if a width is set on the layout with
      {{!Ocpango.Raw.Layout.val-set_width}[Pango.Layout.set_width]}. To turn off
      wrapping, set the width to -1.

      The default value is
      {{!Ocpango.Enums.type-wrapmode.constructor-WORD}[PANGO_WRAP_WORD]}. *)

  external set_width : t -> int -> unit = "ml_pango_layout_set_width"
  (** Sets the width to which the lines of the [PangoLayout] should wrap or get
      ellipsized.

      The default value is -1: no width set. *)

  external set_text : t -> string -> unit = "ml_pango_layout_set_text"
  (** Sets the text of the layout.

      This function validates [text] and renders invalid UTF-8 with a
      placeholder glyph.

      Note that if you have used
      {{!Ocpango.Raw.Layout.val-set_markup}[Pango.Layout.set_markup]} or
      {{!Ocpango.Raw.Layout.val-set_markup_with_accel}[Pango.Layout.set_markup_with_accel]}
      on [layout] before, you may want to call
      {{!Ocpango.Raw.Layout.val-set_attributes}[Pango.Layout.set_attributes]} to
      clear the attributes set on the layout from the markup as this function
      does not clear attributes. *)

  external set_tabs : t -> Tab_array.t option -> unit
    = "ml_pango_layout_set_tabs"
  (** Sets the tabs to use for [layout], overriding the default tabs.

      [PangoLayout] will place content at the next tab position whenever it
      meets a Tab character (U+0009).

      By default, tabs are every 8 spaces. If [tabs] is [None], the default tabs
      are reinstated. [tabs] is copied into the layout; you must free your copy
      of [tabs] yourself.

      Note that tabs and justification conflict with each other: Justification
      will move content away from its tab-aligned positions. The same is true
      for alignments other than
      {{!Ocpango.Enums.type-alignment.constructor-LEFT}[PANGO_ALIGN_LEFT]}. *)

  external set_spacing : t -> int -> unit = "ml_pango_layout_set_spacing"
  (** Sets the amount of spacing in Pango units between the lines of the layout.

      When placing lines with spacing, Pango arranges things so that

      line2.top = line1.bottom + spacing

      The default value is 0.

      Note: Since 1.44, Pango is using the line height (as determined by the
      font) for placing lines when the line spacing factor is set to a non-zero
      value with
      {{!Ocpango.Raw.Layout.val-set_line_spacing}[Pango.Layout.set_line_spacing]}.
      In that case, the [spacing] set with this function is ignored.

      Note: for semantics that are closer to the CSS line-height property, see
      [Pango.attr_line_height_new]. *)

  external set_single_paragraph_mode : t -> bool -> unit
    = "ml_pango_layout_set_single_paragraph_mode"
  (** Sets the single paragraph mode of [layout].

      If [setting] is [true], do not treat newlines and similar characters as
      paragraph separators; instead, keep all text in a single paragraph, and
      display a glyph for paragraph separator characters. Used when you want to
      allow editing of newlines on a single text line.

      The default value is [false]. *)

  external set_markup_with_accel : t -> string -> int -> int
    = "ml_pango_layout_set_markup_with_accel"
  (** Sets the layout text and attribute list from marked-up text.

      See Pango Markup).

      Replaces the current text and attribute list.

      If [accel_marker] is nonzero, the given character will mark the character
      following it as an accelerator. For example, [accel_marker] might be an
      ampersand or underscore. All characters marked as an accelerator will
      receive a
      {{!Ocpango.Enums.type-underline.constructor-LOW}[PANGO_UNDERLINE_LOW]}
      attribute, and the first character so marked will be returned in
      [accel_char]. Two [accel_marker] characters following each other produce a
      single literal [accel_marker] character. *)

  external set_markup : t -> string -> unit = "ml_pango_layout_set_markup"
  (** Sets the layout text and attribute list from marked-up text.

      See Pango Markup).

      Replaces the current text and attribute list.

      This is the same as
      {{!Ocpango.Raw.Layout.val-set_markup_with_accel}[Pango.Layout.set_markup_with_accel]},
      but the markup text isn't scanned for accelerators. *)

  external set_line_spacing : t -> float -> unit
    = "ml_pango_layout_set_line_spacing"
  (** Sets a factor for line spacing.

      Typical values are: 0, 1, 1.5, 2. The default values is 0.

      If [factor] is non-zero, lines are placed so that

      baseline2 = baseline1 + factor * height2

      where height2 is the line height of the second line (as determined by the
      font(s)). In this case, the spacing set with
      {{!Ocpango.Raw.Layout.val-set_spacing}[Pango.Layout.set_spacing]} is
      ignored.

      If [factor] is zero (the default), spacing is applied as before.

      Note: for semantics that are closer to the CSS line-height property, see
      [Pango.attr_line_height_new]. *)

  external set_justify_last_line : t -> bool -> unit
    = "ml_pango_layout_set_justify_last_line"
  (** Sets whether the last line should be stretched to fill the entire width of
      the layout.

      This only has an effect if
      {{!Ocpango.Raw.Layout.val-set_justify}[Pango.Layout.set_justify]} has been
      called as well.

      The default value is [false]. *)

  external set_justify : t -> bool -> unit = "ml_pango_layout_set_justify"
  (** Sets whether each complete line should be stretched to fill the entire
      width of the layout.

      Stretching is typically done by adding whitespace, but for some scripts
      (such as Arabic), the justification may be done in more complex ways, like
      extending the characters.

      Note that this setting is not implemented and so is ignored in Pango older
      than 1.18.

      Note that tabs and justification conflict with each other: Justification
      will move content away from its tab-aligned positions.

      The default value is [false].

      Also see
      {{!Ocpango.Raw.Layout.val-set_justify_last_line}[Pango.Layout.set_justify_last_line]}.
  *)

  external set_indent : t -> int -> unit = "ml_pango_layout_set_indent"
  (** Sets the width in Pango units to indent each paragraph.

      A negative value of [indent] will produce a hanging indentation. That is,
      the first line will have the full width, and subsequent lines will be
      indented by the absolute value of [indent].

      The indent setting is ignored if layout alignment is set to
      {{!Ocpango.Enums.type-alignment.constructor-CENTER}[PANGO_ALIGN_CENTER]}.

      The default value is 0. *)

  external set_height : t -> int -> unit = "ml_pango_layout_set_height"
  (** Sets the height to which the [PangoLayout] should be ellipsized at.

      There are two different behaviors, based on whether [height] is positive
      or negative.

      If [height] is positive, it will be the maximum height of the layout. Only
      lines would be shown that would fit, and if there is any text omitted, an
      ellipsis added. At least one line is included in each paragraph regardless
      of how small the height value is. A value of zero will render exactly one
      line for the entire layout.

      If [height] is negative, it will be the (negative of) maximum number of
      lines per paragraph. That is, the total number of lines shown may well be
      more than this value if the layout contains multiple paragraphs of text.
      The default value of -1 means that the first line of each paragraph is
      ellipsized. This behavior may be changed in the future to act per layout
      instead of per paragraph. File a bug against pango at
      {{:https://gitlab.gnome.org/gnome/pango}https://gitlab.gnome.org/gnome/pango}
      if your code relies on this behavior.

      Height setting only has effect if a positive width is set on [layout] and
      ellipsization mode of [layout] is not
      {{!Ocpango.Enums.type-ellipsizemode.constructor-NONE}[PANGO_ELLIPSIZE_NONE]}.
      The behavior is undefined if a height other than -1 is set and
      ellipsization mode is set to
      {{!Ocpango.Enums.type-ellipsizemode.constructor-NONE}[PANGO_ELLIPSIZE_NONE]},
      and may change in the future. *)

  external set_font_description : t -> Font_description.t option -> unit
    = "ml_pango_layout_set_font_description"
  (** Sets the default font description for the layout.

      If no font description is set on the layout, the font description from the
      layout's context is used. *)

  external set_ellipsize : t -> Ocpango_enums.ellipsizemode -> unit
    = "ml_pango_layout_set_ellipsize"
  (** Sets the type of ellipsization being performed for [layout].

      Depending on the ellipsization mode [ellipsize] text is removed from the
      start, middle, or end of text so they fit within the width and height of
      layout set with
      {{!Ocpango.Raw.Layout.val-set_width}[Pango.Layout.set_width]} and
      {{!Ocpango.Raw.Layout.val-set_height}[Pango.Layout.set_height]}.

      If the layout contains characters such as newlines that force it to be
      layed out in multiple paragraphs, then whether each paragraph is
      ellipsized separately or the entire layout is ellipsized as a whole
      depends on the set height of the layout.

      The default value is
      {{!Ocpango.Enums.type-ellipsizemode.constructor-NONE}[PANGO_ELLIPSIZE_NONE]}.

      See {{!Ocpango.Raw.Layout.val-set_height}[Pango.Layout.set_height]} for
      details. *)

  external set_auto_dir : t -> bool -> unit = "ml_pango_layout_set_auto_dir"
  (** Sets whether to calculate the base direction for the layout according to
      its contents.

      When this flag is on (the default), then paragraphs in [layout] that begin
      with strong right-to-left characters (Arabic and Hebrew principally), will
      have right-to-left layout, paragraphs with letters from other scripts will
      have left-to-right layout. Paragraphs with only neutral characters get
      their direction from the surrounding paragraphs.

      When [false], the choice between left-to-right and right-to-left layout is
      done according to the base direction of the layout's [PangoContext]. (See
      {{!Ocpango.Raw.Context.val-set_base_dir}[Pango.Context.set_base_dir]}).

      When the auto-computed direction of a paragraph differs from the base
      direction of the context, the interpretation of
      {{!Ocpango.Enums.type-alignment.constructor-LEFT}[PANGO_ALIGN_LEFT]} and
      {{!Ocpango.Enums.type-alignment.constructor-RIGHT}[PANGO_ALIGN_RIGHT]} are
      swapped. *)

  external set_attributes : t -> Attr_list.t option -> unit
    = "ml_pango_layout_set_attributes"
  (** Sets the text attributes for a layout object.

      References [attrs], so the caller can unref its reference. *)

  external set_alignment : t -> Ocpango_enums.alignment -> unit
    = "ml_pango_layout_set_alignment"
  (** Sets the alignment for the layout: how partial lines are positioned within
      the horizontal space available.

      The default alignment is
      {{!Ocpango.Enums.type-alignment.constructor-LEFT}[PANGO_ALIGN_LEFT]}. *)

  external serialize : t -> Ocpango_enums.layoutserializeflags -> Glib_bytes.t
    = "ml_pango_layout_serialize"
  (** Serializes the [layout] for later deserialization via
      [Pango.Layout.deserialize].

      There are no guarantees about the format of the output across different
      versions of Pango and [Pango.Layout.deserialize] will reject data that it
      cannot parse.

      The intended use of this function is testing, benchmarking and debugging.
      The format is not meant as a permanent storage format. *)

  external move_cursor_visually : t -> bool -> int -> int -> int -> int * int
    = "ml_pango_layout_move_cursor_visually"
  (** Computes a new cursor position from an old position and a direction.

      If [direction] is positive, then the new position will cause the strong or
      weak cursor to be displayed one position to right of where it was with the
      old cursor position. If [direction] is negative, it will be moved to the
      left.

      In the presence of bidirectional text, the correspondence between logical
      and visual order will depend on the direction of the current run, and
      there may be jumps when the cursor is moved off of the end of a run.

      Motion here is in cursor positions, not in characters, so a single call to
      this function may move the cursor over multiple characters when multiple
      characters combine to form a single grapheme. *)

  external is_wrapped : t -> bool = "ml_pango_layout_is_wrapped"
  (** Queries whether the layout had to wrap any paragraphs.

      This returns [true] if a positive width is set on [layout], and there are
      paragraphs exceeding the layout width that have to be wrapped. *)

  external is_ellipsized : t -> bool = "ml_pango_layout_is_ellipsized"
  (** Queries whether the layout had to ellipsize any paragraphs.

      This returns [true] if the ellipsization mode for [layout] is not
      {{!Ocpango.Enums.type-ellipsizemode.constructor-NONE}[PANGO_ELLIPSIZE_NONE]},
      a positive width is set on [layout], and there are paragraphs exceeding
      that width that have to be ellipsized. *)

  external index_to_pos : t -> int -> Rectangle.t
    = "ml_pango_layout_index_to_pos"
  (** Converts from an index within a [PangoLayout] to the onscreen position
      corresponding to the grapheme at that index.

      The returns is represented as rectangle. Note that [pos->x] is always the
      leading edge of the grapheme and [pos->x + pos->width] the trailing edge
      of the grapheme. If the directionality of the grapheme is right-to-left,
      then [pos->width] will be negative. *)

  external index_to_line_x : t -> int -> bool -> int * int
    = "ml_pango_layout_index_to_line_x"
  (** Converts from byte [index_] within the [layout] to line and X position.

      The X position is measured from the left edge of the line. *)

  external get_wrap : t -> Ocpango_enums.wrapmode = "ml_pango_layout_get_wrap"
  (** Gets the wrap mode for the layout.

      Use {{!Ocpango.Raw.Layout.val-is_wrapped}[Pango.Layout.is_wrapped]} to
      query whether any paragraphs were actually wrapped. *)

  external get_width : t -> int = "ml_pango_layout_get_width"
  (** Gets the width to which the lines of the [PangoLayout] should wrap. *)

  external get_unknown_glyphs_count : t -> int
    = "ml_pango_layout_get_unknown_glyphs_count"
  (** Counts the number of unknown glyphs in [layout].

      This function can be used to determine if there are any fonts available to
      render all characters in a certain string, or when used in combination
      with
      {{!Ocpango.Enums.type-attrtype.constructor-FALLBACK}[PANGO_ATTR_FALLBACK]},
      to check if a certain font supports all the characters in the string. *)

  external get_text : t -> string = "ml_pango_layout_get_text"
  (** Gets the text in the layout.

      The returned text should not be freed or modified. *)

  external get_tabs : t -> Tab_array.t option = "ml_pango_layout_get_tabs"
  (** Gets the current [PangoTabArray] used by this layout.

      If no [PangoTabArray] has been set, then the default tabs are in use and
      [None] is returned. Default tabs are every 8 spaces.

      The return value should be freed with [Pango.TabArray.free]. *)

  external get_spacing : t -> int = "ml_pango_layout_get_spacing"
  (** Gets the amount of spacing between the lines of the layout. *)

  external get_size : t -> int * int = "ml_pango_layout_get_size"
  (** Determines the logical width and height of a [PangoLayout] in Pango units.

      This is simply a convenience function around
      {{!Ocpango.Raw.Layout.val-get_extents}[Pango.Layout.get_extents]}. *)

  external get_single_paragraph_mode : t -> bool
    = "ml_pango_layout_get_single_paragraph_mode"
  (** Obtains whether [layout] is in single paragraph mode.

      See
      {{!Ocpango.Raw.Layout.val-set_single_paragraph_mode}[Pango.Layout.set_single_paragraph_mode]}.
  *)

  external get_serial : t -> int = "ml_pango_layout_get_serial"
  [@@ocaml.doc
    "Returns the current serial number of [layout].\n\n\
    \  The serial number is initialized to an small number larger than zero\n\
    \  when a new layout is created and is increased whenever the layout is\n\
    \  changed using any of the setter functions, or the [PangoContext] it\n\
    \  uses has changed. The serial may wrap, but will never have the value 0.\n\
    \  Since it can wrap, never compare it with \"less than\", always use \
     \"not equals\".\n\n\
    \  This can be used to automatically detect changes to a [PangoLayout],\n\
    \  and is useful for example to decide whether a layout needs redrawing.\n\
    \  To force the serial to be increased, use\n\
    \  \
     {{!Ocpango.Raw.Layout.val-context_changed}[Pango.Layout.context_changed]}."]

  external get_pixel_size : t -> int * int = "ml_pango_layout_get_pixel_size"
  (** Determines the logical width and height of a [PangoLayout] in device
      units.

      {{!Ocpango.Raw.Layout.val-get_size}[Pango.Layout.get_size]} returns the
      width and height scaled by {{!Ocpango.Constants.scale}[PANGO_SCALE]}. This
      is simply a convenience function around
      {{!Ocpango.Raw.Layout.val-get_pixel_extents}[Pango.Layout.get_pixel_extents]}.
  *)

  external get_pixel_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_get_pixel_extents"
  (** Computes the logical and ink extents of [layout] in device units.

      This function just calls
      {{!Ocpango.Raw.Layout.val-get_extents}[Pango.Layout.get_extents]} followed
      by two [extents_to_pixels] calls, rounding [ink_rect] and [logical_rect]
      such that the rounded rectangles fully contain the unrounded one (that is,
      passes them as first argument to [Pango.extents_to_pixels]). *)

  external get_log_attrs_readonly : t -> Log_attr.t array
    = "ml_pango_layout_get_log_attrs_readonly"
  (** Retrieves an array of logical attributes for each character in the
      [layout].

      This is a faster alternative to
      {{!Ocpango.Raw.Layout.val-get_log_attrs}[Pango.Layout.get_log_attrs]}. The
      returned array is part of [layout] and must not be modified. Modifying the
      layout will invalidate the returned array.

      The number of attributes returned in [n_attrs] will be one more than the
      total number of characters in the layout, since there need to be
      attributes corresponding to both the position before the first character
      and the position after the last character. *)

  external get_log_attrs : t -> Log_attr.t array
    = "ml_pango_layout_get_log_attrs"
  (** Retrieves an array of logical attributes for each character in the
      [layout]. *)

  external get_lines_readonly : t -> Layout_line.t list
    = "ml_pango_layout_get_lines_readonly"
  (** Returns the lines of the [layout] as a list.

      This is a faster alternative to
      {{!Ocpango.Raw.Layout.val-get_lines}[Pango.Layout.get_lines]}, but the
      user is not expected to modify the contents of the lines (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_lines : t -> Layout_line.t list = "ml_pango_layout_get_lines"
  (** Returns the lines of the [layout] as a list.

      Use the faster
      {{!Ocpango.Raw.Layout.val-get_lines_readonly}[Pango.Layout.get_lines_readonly]}
      if you do not plan to modify the contents of the lines (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_line_spacing : t -> float = "ml_pango_layout_get_line_spacing"
  (** Gets the line spacing factor of [layout].

      See
      {{!Ocpango.Raw.Layout.val-set_line_spacing}[Pango.Layout.set_line_spacing]}.
  *)

  external get_line_readonly : t -> int -> Layout_line.t option
    = "ml_pango_layout_get_line_readonly"
  (** Retrieves a particular line from a [PangoLayout].

      This is a faster alternative to
      {{!Ocpango.Raw.Layout.val-get_line}[Pango.Layout.get_line]}, but the user
      is not expected to modify the contents of the line (glyphs, glyph widths,
      etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_line_count : t -> int = "ml_pango_layout_get_line_count"
  (** Retrieves the count of lines for the [layout]. *)

  external get_line : t -> int -> Layout_line.t option
    = "ml_pango_layout_get_line"
  (** Retrieves a particular line from a [PangoLayout].

      Use the faster
      {{!Ocpango.Raw.Layout.val-get_line_readonly}[Pango.Layout.get_line_readonly]}
      if you do not plan to modify the contents of the line (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_justify_last_line : t -> bool
    = "ml_pango_layout_get_justify_last_line"
  (** Gets whether the last line should be stretched to fill the entire width of
      the layout. *)

  external get_justify : t -> bool = "ml_pango_layout_get_justify"
  (** Gets whether each complete line should be stretched to fill the entire
      width of the layout. *)

  external get_iter : t -> Layout_iter.t = "ml_pango_layout_get_iter"
  (** Returns an iterator to iterate over the visual extents of the layout. *)

  external get_indent : t -> int = "ml_pango_layout_get_indent"
  (** Gets the paragraph indent width in Pango units.

      A negative value indicates a hanging indentation. *)

  external get_height : t -> int = "ml_pango_layout_get_height"
  (** Gets the height of layout used for ellipsization.

      See {{!Ocpango.Raw.Layout.val-set_height}[Pango.Layout.set_height]} for
      details. *)

  external get_font_description : t -> Font_description.t option
    = "ml_pango_layout_get_font_description"
  (** Gets the font description for the layout, if any. *)

  external get_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_get_extents"
  (** Computes the logical and ink extents of [layout].

      Logical extents are usually what you want for positioning things. Note
      that both extents may have non-zero x and y. You may want to use those to
      offset where you render the layout. Not doing that is a very typical bug
      that shows up as right-to-left layouts not being correctly positioned in a
      layout with a set width.

      The extents are given in layout coordinates and in Pango units; layout
      coordinates begin at the top left corner of the layout. *)

  external get_ellipsize : t -> Ocpango_enums.ellipsizemode
    = "ml_pango_layout_get_ellipsize"
  (** Gets the type of ellipsization being performed for [layout].

      See {{!Ocpango.Raw.Layout.val-set_ellipsize}[Pango.Layout.set_ellipsize]}.

      Use {{!Ocpango.Raw.Layout.val-is_ellipsized}[Pango.Layout.is_ellipsized]}
      to query whether any paragraphs were actually ellipsized. *)

  external get_direction : t -> int -> Ocpango_enums.direction
    = "ml_pango_layout_get_direction"
  (** Gets the text direction at the given character position in [layout]. *)

  external get_cursor_pos : t -> int -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_get_cursor_pos"
  (** Given an index within a layout, determines the positions that of the
      strong and weak cursors if the insertion point is at that index.

      The position of each cursor is stored as a zero-width rectangle with the
      height of the run extents.

      Cursor positions

      The strong cursor location is the location where characters of the
      directionality equal to the base direction of the layout are inserted. The
      weak cursor location is the location where characters of the
      directionality opposite to the base direction of the layout are inserted.

      The following example shows text with both a strong and a weak cursor.

      Strong and weak cursors

      The strong cursor has a little arrow pointing to the right, the weak
      cursor to the left. Typing a 'c' in this situation will insert the
      character after the 'b', and typing another Hebrew character, like 'ג',
      will insert it at the end. *)

  external get_context :
    t -> Context_and__font_and__font_map_and__fontset.Context.t
    = "ml_pango_layout_get_context"
  (** Retrieves the [PangoContext] used for this layout. *)

  external get_character_count : t -> int
    = "ml_pango_layout_get_character_count"
  (** Returns the number of Unicode characters in the the text of [layout]. *)

  external get_caret_pos : t -> int -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_get_caret_pos"
  (** Given an index within a layout, determines the positions that of the
      strong and weak cursors if the insertion point is at that index.

      This is a variant of
      {{!Ocpango.Raw.Layout.val-get_cursor_pos}[Pango.Layout.get_cursor_pos]}
      that applies font metric information about caret slope and offset to the
      positions it returns.

      Caret metrics *)

  external get_baseline : t -> int = "ml_pango_layout_get_baseline"
  (** Gets the Y position of baseline of the first line in [layout]. *)

  external get_auto_dir : t -> bool = "ml_pango_layout_get_auto_dir"
  (** Gets whether to calculate the base direction for the layout according to
      its contents.

      See {{!Ocpango.Raw.Layout.val-set_auto_dir}[Pango.Layout.set_auto_dir]}.
  *)

  external get_attributes : t -> Attr_list.t option
    = "ml_pango_layout_get_attributes"
  (** Gets the attribute list for the layout, if any. *)

  external get_alignment : t -> Ocpango_enums.alignment
    = "ml_pango_layout_get_alignment"
  (** Gets the alignment for the layout: how partial lines are positioned within
      the horizontal space available. *)

  external copy : t -> t = "ml_pango_layout_copy"
  (** Creates a deep copy-by-value of the layout.

      The attribute list, tab array, and text from the original layout are all
      copied by value. *)

  external context_changed : t -> unit = "ml_pango_layout_context_changed"
  (** Forces recomputation of any state in the [PangoLayout] that might depend
      on the layout's context.

      This function should be called if you make changes to the context
      subsequent to creating the layout. *)
end

and Layout_iter : sig
  type t = [ `pango_layout_iter ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_pango_layout_iter_get_type"

  (* Methods *)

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

  external get_run_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_iter_get_run_extents"
  (** Gets the extents of the current run in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.
  *)

  external get_run_baseline : t -> int = "ml_pango_layout_iter_get_run_baseline"
  (** Gets the Y position of the current run's baseline, in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.

      The run baseline can be different from the line baseline, for example due
      to superscript or subscript positioning. *)

  external get_line_yrange : t -> int * int
    = "ml_pango_layout_iter_get_line_yrange"
  (** Divides the vertical space in the [PangoLayout] being iterated over
      between the lines in the layout, and returns the space belonging to the
      current line.

      A line's range includes the line's logical extents. plus half of the
      spacing above and below the line, if
      {{!Ocpango.Raw.Layout.val-set_spacing}[Pango.Layout.set_spacing]} has been
      called to set layout spacing. The Y positions are in layout coordinates
      (origin at top left of the entire layout).

      Note: Since 1.44, Pango uses line heights for placing lines, and there may
      be gaps between the ranges returned by this function. *)

  external get_line_readonly : t -> Layout_line.t option
    = "ml_pango_layout_iter_get_line_readonly"
  (** Gets the current line for read-only access.

      This is a faster alternative to
      {{!Ocpango.Raw.Layout_iter.val-get_line}[Pango.LayoutIter.get_line]}, but
      the user is not expected to modify the contents of the line (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_line_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_iter_get_line_extents"
  (** Obtains the extents of the current line.

      Extents are in layout coordinates (origin is the top-left corner of the
      entire [PangoLayout]). Thus the extents returned by this function will be
      the same width/height but not at the same x/y as the extents returned from
      {{!Ocpango.Raw.Layout_line.val-get_extents}[Pango.LayoutLine.get_extents]}.
  *)

  external get_line : t -> Layout_line.t option
    = "ml_pango_layout_iter_get_line"
  (** Gets the current line.

      Use the faster
      {{!Ocpango.Raw.Layout_iter.val-get_line_readonly}[Pango.LayoutIter.get_line_readonly]}
      if you do not plan to modify the contents of the line (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_layout_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_iter_get_layout_extents"
  (** Obtains the extents of the [PangoLayout] being iterated over. *)

  external get_layout : t -> Layout.t option = "ml_pango_layout_iter_get_layout"
  (** Gets the layout associated with a [PangoLayoutIter]. *)

  external get_index : t -> int = "ml_pango_layout_iter_get_index"
  (** Gets the current byte index.

      Note that iterating forward by char moves in visual order, not logical
      order, so indexes may not be sequential. Also, the index may be equal to
      the length of the text in the layout, if on the [None] run (see
      [Pango.LayoutIter.get_run]). *)

  external get_cluster_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_iter_get_cluster_extents"
  (** Gets the extents of the current cluster, in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.
  *)

  external get_char_extents : t -> Rectangle.t
    = "ml_pango_layout_iter_get_char_extents"
  (** Gets the extents of the current character, in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.

      Only logical extents can sensibly be obtained for characters; ink extents
      make sense only down to the level of clusters. *)

  external get_baseline : t -> int = "ml_pango_layout_iter_get_baseline"
  (** Gets the Y position of the current line's baseline, in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.
  *)

  external at_last_line : t -> bool = "ml_pango_layout_iter_at_last_line"
  (** Determines whether [iter] is on the last line of the layout. *)
end = struct
  type t = [ `pango_layout_iter ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_pango_layout_iter_get_type"

  (* Methods *)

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

  external get_run_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_iter_get_run_extents"
  (** Gets the extents of the current run in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.
  *)

  external get_run_baseline : t -> int = "ml_pango_layout_iter_get_run_baseline"
  (** Gets the Y position of the current run's baseline, in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.

      The run baseline can be different from the line baseline, for example due
      to superscript or subscript positioning. *)

  external get_line_yrange : t -> int * int
    = "ml_pango_layout_iter_get_line_yrange"
  (** Divides the vertical space in the [PangoLayout] being iterated over
      between the lines in the layout, and returns the space belonging to the
      current line.

      A line's range includes the line's logical extents. plus half of the
      spacing above and below the line, if
      {{!Ocpango.Raw.Layout.val-set_spacing}[Pango.Layout.set_spacing]} has been
      called to set layout spacing. The Y positions are in layout coordinates
      (origin at top left of the entire layout).

      Note: Since 1.44, Pango uses line heights for placing lines, and there may
      be gaps between the ranges returned by this function. *)

  external get_line_readonly : t -> Layout_line.t option
    = "ml_pango_layout_iter_get_line_readonly"
  (** Gets the current line for read-only access.

      This is a faster alternative to
      {{!Ocpango.Raw.Layout_iter.val-get_line}[Pango.LayoutIter.get_line]}, but
      the user is not expected to modify the contents of the line (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_line_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_iter_get_line_extents"
  (** Obtains the extents of the current line.

      Extents are in layout coordinates (origin is the top-left corner of the
      entire [PangoLayout]). Thus the extents returned by this function will be
      the same width/height but not at the same x/y as the extents returned from
      {{!Ocpango.Raw.Layout_line.val-get_extents}[Pango.LayoutLine.get_extents]}.
  *)

  external get_line : t -> Layout_line.t option
    = "ml_pango_layout_iter_get_line"
  (** Gets the current line.

      Use the faster
      {{!Ocpango.Raw.Layout_iter.val-get_line_readonly}[Pango.LayoutIter.get_line_readonly]}
      if you do not plan to modify the contents of the line (glyphs, glyph
      widths, etc.).

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external get_layout_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_iter_get_layout_extents"
  (** Obtains the extents of the [PangoLayout] being iterated over. *)

  external get_layout : t -> Layout.t option = "ml_pango_layout_iter_get_layout"
  (** Gets the layout associated with a [PangoLayoutIter]. *)

  external get_index : t -> int = "ml_pango_layout_iter_get_index"
  (** Gets the current byte index.

      Note that iterating forward by char moves in visual order, not logical
      order, so indexes may not be sequential. Also, the index may be equal to
      the length of the text in the layout, if on the [None] run (see
      [Pango.LayoutIter.get_run]). *)

  external get_cluster_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_iter_get_cluster_extents"
  (** Gets the extents of the current cluster, in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.
  *)

  external get_char_extents : t -> Rectangle.t
    = "ml_pango_layout_iter_get_char_extents"
  (** Gets the extents of the current character, in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.

      Only logical extents can sensibly be obtained for characters; ink extents
      make sense only down to the level of clusters. *)

  external get_baseline : t -> int = "ml_pango_layout_iter_get_baseline"
  (** Gets the Y position of the current line's baseline, in layout coordinates.

      Layout coordinates have the origin at the top left of the entire layout.
  *)

  external at_last_line : t -> bool = "ml_pango_layout_iter_at_last_line"
  (** Determines whether [iter] is on the last line of the layout. *)
end

and Layout_line : sig
  type t = [ `pango_layout_line ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_pango_layout_line_get_type"

  (* Methods *)

  external x_to_index : t -> int -> bool * int * int
    = "ml_pango_layout_line_x_to_index"
  (** Converts from x offset to the byte index of the corresponding character
      within the text of the layout.

      If [x_pos] is outside the line, [index_] and [trailing] will point to the
      very first or very last position in the line. This determination is based
      on the resolved direction of the paragraph; for example, if the resolved
      direction is right-to-left, then an X position to the right of the line
      (after it) results in 0 being stored in [index_] and [trailing]. An X
      position to the left of the line results in [index_] pointing to the
      (logical) last grapheme in the line and [trailing] being set to the number
      of characters in that grapheme. The reverse is true for a left-to-right
      line.

      @raise Invalid_argument if the record's [layout] is gone. *)

  external ref : t -> t option = "ml_pango_layout_line_ref"
  (** Increase the reference count of a [PangoLayoutLine] by one.

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external is_paragraph_start : t -> bool
    = "ml_pango_layout_line_is_paragraph_start"
  (** Returns whether this is the first line of the paragraph. *)

  external index_to_x : t -> int -> bool -> int
    = "ml_pango_layout_line_index_to_x"
  (** Converts an index within a line to a X position.

      @raise Invalid_argument if the record's [layout] is gone. *)

  external get_x_ranges : t -> int -> int -> int array
    = "ml_pango_layout_line_get_x_ranges"
  (** Gets a list of visual ranges corresponding to a given logical range.

      This list is not necessarily minimal - there may be consecutive ranges
      which are adjacent. The ranges will be sorted from left to right. The
      ranges are with respect to the left edge of the entire layout, not with
      respect to the line.

      @raise Invalid_argument if the record's [layout] is gone. *)

  external get_start_index : t -> int = "ml_pango_layout_line_get_start_index"
  (** Returns the start index of the line, as byte index into the text of the
      layout. *)

  external get_resolved_direction : t -> Ocpango_enums.direction
    = "ml_pango_layout_line_get_resolved_direction"
  (** Returns the resolved direction of the line. *)

  external get_pixel_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_line_get_pixel_extents"
  (** Computes the logical and ink extents of [layout_line] in device units.

      This function just calls
      {{!Ocpango.Raw.Layout_line.val-get_extents}[Pango.LayoutLine.get_extents]}
      followed by two [extents_to_pixels] calls, rounding [ink_rect] and
      [logical_rect] such that the rounded rectangles fully contain the
      unrounded one (that is, passes them as first argument to
      [extents_to_pixels]).

      @raise Invalid_argument if the record's [layout] is gone. *)

  external get_length : t -> int = "ml_pango_layout_line_get_length"
  (** Returns the length of the line, in bytes. *)

  external get_height : t -> int = "ml_pango_layout_line_get_height"
  (** Computes the height of the line, as the maximum of the heights of fonts
      used in this line.

      Note that the actual baseline-to-baseline distance between lines of text
      is influenced by other factors, such as
      {{!Ocpango.Raw.Layout.val-set_spacing}[Pango.Layout.set_spacing]} and
      {{!Ocpango.Raw.Layout.val-set_line_spacing}[Pango.Layout.set_line_spacing]}.

      @raise Invalid_argument if the record's [layout] is gone. *)

  external get_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_line_get_extents"
  (** Computes the logical and ink extents of a layout line.

      See
      {{!Ocpango.Raw.Font.val-get_glyph_extents}[Pango.Font.get_glyph_extents]}
      for details about the interpretation of the rectangles.

      @raise Invalid_argument if the record's [layout] is gone. *)

  (* Fields *)

  external layout : t -> Layout.t option
    = "ml_pango_layout_line_field_get_layout"
  (** the layout this line belongs to, might be [None] *)

  external start_index : t -> int = "ml_pango_layout_line_field_get_start_index"
  (** start of line as byte index into layout->text *)

  external length : t -> int = "ml_pango_layout_line_field_get_length"
  (** length of line in bytes *)

  external resolved_dir : t -> int
    = "ml_pango_layout_line_field_get_resolved_dir"
  (** [Resolved] PangoDirection of line *)
end = struct
  type t = [ `pango_layout_line ] Gobject.record

  external gtype : unit -> Gobject.Type.t = "ml_pango_layout_line_get_type"

  (* Methods *)

  external x_to_index : t -> int -> bool * int * int
    = "ml_pango_layout_line_x_to_index"
  (** Converts from x offset to the byte index of the corresponding character
      within the text of the layout.

      If [x_pos] is outside the line, [index_] and [trailing] will point to the
      very first or very last position in the line. This determination is based
      on the resolved direction of the paragraph; for example, if the resolved
      direction is right-to-left, then an X position to the right of the line
      (after it) results in 0 being stored in [index_] and [trailing]. An X
      position to the left of the line results in [index_] pointing to the
      (logical) last grapheme in the line and [trailing] being set to the number
      of characters in that grapheme. The reverse is true for a left-to-right
      line.

      @raise Invalid_argument if the record's [layout] is gone. *)

  external ref : t -> t option = "ml_pango_layout_line_ref"
  (** Increase the reference count of a [PangoLayoutLine] by one.

      The result holds on to what it needs, so OCaml code doesn't have to keep
      the value it came from. *)

  external is_paragraph_start : t -> bool
    = "ml_pango_layout_line_is_paragraph_start"
  (** Returns whether this is the first line of the paragraph. *)

  external index_to_x : t -> int -> bool -> int
    = "ml_pango_layout_line_index_to_x"
  (** Converts an index within a line to a X position.

      @raise Invalid_argument if the record's [layout] is gone. *)

  external get_x_ranges : t -> int -> int -> int array
    = "ml_pango_layout_line_get_x_ranges"
  (** Gets a list of visual ranges corresponding to a given logical range.

      This list is not necessarily minimal - there may be consecutive ranges
      which are adjacent. The ranges will be sorted from left to right. The
      ranges are with respect to the left edge of the entire layout, not with
      respect to the line.

      @raise Invalid_argument if the record's [layout] is gone. *)

  external get_start_index : t -> int = "ml_pango_layout_line_get_start_index"
  (** Returns the start index of the line, as byte index into the text of the
      layout. *)

  external get_resolved_direction : t -> Ocpango_enums.direction
    = "ml_pango_layout_line_get_resolved_direction"
  (** Returns the resolved direction of the line. *)

  external get_pixel_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_line_get_pixel_extents"
  (** Computes the logical and ink extents of [layout_line] in device units.

      This function just calls
      {{!Ocpango.Raw.Layout_line.val-get_extents}[Pango.LayoutLine.get_extents]}
      followed by two [extents_to_pixels] calls, rounding [ink_rect] and
      [logical_rect] such that the rounded rectangles fully contain the
      unrounded one (that is, passes them as first argument to
      [extents_to_pixels]).

      @raise Invalid_argument if the record's [layout] is gone. *)

  external get_length : t -> int = "ml_pango_layout_line_get_length"
  (** Returns the length of the line, in bytes. *)

  external get_height : t -> int = "ml_pango_layout_line_get_height"
  (** Computes the height of the line, as the maximum of the heights of fonts
      used in this line.

      Note that the actual baseline-to-baseline distance between lines of text
      is influenced by other factors, such as
      {{!Ocpango.Raw.Layout.val-set_spacing}[Pango.Layout.set_spacing]} and
      {{!Ocpango.Raw.Layout.val-set_line_spacing}[Pango.Layout.set_line_spacing]}.

      @raise Invalid_argument if the record's [layout] is gone. *)

  external get_extents : t -> Rectangle.t * Rectangle.t
    = "ml_pango_layout_line_get_extents"
  (** Computes the logical and ink extents of a layout line.

      See
      {{!Ocpango.Raw.Font.val-get_glyph_extents}[Pango.Font.get_glyph_extents]}
      for details about the interpretation of the rectangles.

      @raise Invalid_argument if the record's [layout] is gone. *)

  (* Fields *)

  external layout : t -> Layout.t option
    = "ml_pango_layout_line_field_get_layout"
  (** the layout this line belongs to, might be [None] *)

  external start_index : t -> int = "ml_pango_layout_line_field_get_start_index"
  (** start of line as byte index into layout->text *)

  external length : t -> int = "ml_pango_layout_line_field_get_length"
  (** length of line in bytes *)

  external resolved_dir : t -> int
    = "ml_pango_layout_line_field_get_resolved_dir"
  (** [Resolved] PangoDirection of line *)
end
