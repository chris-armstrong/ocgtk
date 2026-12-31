(** The classes of {!Ocgtk.Text_buffer}, {!Ocgtk.Text_mark}, defined together
    because they refer to each other. Each has a module of its own that
    re-exports it; use that module rather than this one. *)

(** {b The methods, signals and properties of a [TextBuffer].}

    Stores text and attributes for display in a [GtkTextView].

    You may wish to begin by reading the text widget conceptual overview, which
    gives an overview of all the objects and data types related to the text
    widget and how they work together.

    GtkTextBuffer can support undoing changes to the buffer content, see
    {{!Ocgtk.Text_buffer.class-type-text_buffer_t.method-set_enable_undo}[Gtk.TextBuffer.set_enable_undo]}.
*)
class type text_buffer_t = object
  (** {2:signals Signals} *)

  method on_apply_tag :
    ?after:bool ->
    callback:
      (tag:Text_tag.text_tag_t ->
      start:Raw.Text_iter.t ->
      end_:Raw.Text_iter.t ->
      unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted to apply a tag to a range of text in a [GtkTextBuffer].

      Applying actually occurs in the default handler.

      Note that if your handler runs before the default handler it must not
      invalidate the [start] and [end] iters (or has to revalidate them).

      See also: [Gtk.TextBuffer.apply_tag], [Gtk.TextBuffer.insert_with_tags],
      [Gtk.TextBuffer.insert_range].

      [start] and [end_] are only valid until the handler returns. Using them
      after that raises [Failure]. To keep one, use the [copy] function of its
      module. *)

  method on_begin_user_action :
    ?after:bool -> callback:(unit -> unit) -> unit -> Gobject.Signal.handler_id
  (** Emitted at the beginning of a single user-visible operation on a
      [GtkTextBuffer].

      See also: [Gtk.TextBuffer.begin_user_action],
      [Gtk.TextBuffer.insert_interactive],
      [Gtk.TextBuffer.insert_range_interactive],
      [Gtk.TextBuffer.delete_interactive], [Gtk.TextBuffer.backspace],
      [Gtk.TextBuffer.delete_selection]. *)

  method on_changed :
    ?after:bool -> callback:(unit -> unit) -> unit -> Gobject.Signal.handler_id
  (** Emitted when the content of a [GtkTextBuffer] has changed. *)

  method on_delete_range :
    ?after:bool ->
    callback:(start:Raw.Text_iter.t -> end_:Raw.Text_iter.t -> unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted to delete a range from a [GtkTextBuffer].

      Note that if your handler runs before the default handler it must not
      invalidate the [start] and [end] iters (or has to revalidate them). The
      default signal handler revalidates the [start] and [end] iters to both
      point to the location where text was deleted. Handlers which run after the
      default handler (see [g_signal_connect_after ()]) do not have access to
      the deleted text.

      See also: [Gtk.TextBuffer.delete].

      [start] and [end_] are only valid until the handler returns. Using them
      after that raises [Failure]. To keep one, use the [copy] function of its
      module. *)

  method on_end_user_action :
    ?after:bool -> callback:(unit -> unit) -> unit -> Gobject.Signal.handler_id
  (** Emitted at the end of a single user-visible operation on the
      [GtkTextBuffer].

      See also: [Gtk.TextBuffer.end_user_action],
      [Gtk.TextBuffer.insert_interactive],
      [Gtk.TextBuffer.insert_range_interactive],
      [Gtk.TextBuffer.delete_interactive], [Gtk.TextBuffer.backspace],
      [Gtk.TextBuffer.delete_selection], [Gtk.TextBuffer.backspace]. *)

  method on_insert_child_anchor :
    ?after:bool ->
    callback:
      (location:Raw.Text_iter.t ->
      anchor:Text_child_anchor.text_child_anchor_t ->
      unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted to insert a [GtkTextChildAnchor] in a [GtkTextBuffer].

      Insertion actually occurs in the default handler.

      Note that if your handler runs before the default handler it must not
      invalidate the [location] iter (or has to revalidate it). The default
      signal handler revalidates it to be placed after the inserted [anchor].

      See also: [Gtk.TextBuffer.insert_child_anchor].

      [location] is only valid until the handler returns. Using it after that
      raises [Failure]. To keep it, use the [copy] function of its module. *)

  method on_insert_paintable :
    ?after:bool ->
    callback:
      (location:Raw.Text_iter.t ->
      paintable:Ocgdk.Paintable.paintable_t ->
      unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted to insert a [GdkPaintable] in a [GtkTextBuffer].

      Insertion actually occurs in the default handler.

      Note that if your handler runs before the default handler it must not
      invalidate the [location] iter (or has to revalidate it). The default
      signal handler revalidates it to be placed after the inserted [paintable].

      See also: [Gtk.TextBuffer.insert_paintable].

      [location] is only valid until the handler returns. Using it after that
      raises [Failure]. To keep it, use the [copy] function of its module. *)

  method on_insert_text :
    ?after:bool ->
    callback:(location:Raw.Text_iter.t -> text:string -> len:int -> unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted to insert text in a [GtkTextBuffer].

      Insertion actually occurs in the default handler.

      Note that if your handler runs before the default handler it must not
      invalidate the [location] iter (or has to revalidate it). The default
      signal handler revalidates it to point to the end of the inserted text.

      See also: [Gtk.TextBuffer.insert], [Gtk.TextBuffer.insert_range].

      [location] is only valid until the handler returns. Using it after that
      raises [Failure]. To keep it, use the [copy] function of its module. *)

  method on_mark_deleted :
    ?after:bool ->
    callback:(mark:text_mark_t -> unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted as notification after a [GtkTextMark] is deleted.

      See also: [Gtk.TextBuffer.delete_mark]. *)

  method on_mark_set :
    ?after:bool ->
    callback:(location:Raw.Text_iter.t -> mark:text_mark_t -> unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted as notification after a [GtkTextMark] is set.

      See also: [Gtk.TextBuffer.create_mark], [Gtk.TextBuffer.move_mark].

      [location] is only valid until the handler returns. Using it after that
      raises [Failure]. To keep it, use the [copy] function of its module. *)

  method on_modified_changed :
    ?after:bool -> callback:(unit -> unit) -> unit -> Gobject.Signal.handler_id
  (** Emitted when the modified bit of a [GtkTextBuffer] flips.

      See also: [Gtk.TextBuffer.set_modified]. *)

  method on_paste_done :
    ?after:bool ->
    callback:(clipboard:Ocgdk.Clipboard.clipboard_t -> unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted after paste operation has been completed.

      This is useful to properly scroll the view to the end of the pasted text.
      See [Gtk.TextBuffer.paste_clipboard] for more details. *)

  method on_redo :
    ?after:bool -> callback:(unit -> unit) -> unit -> Gobject.Signal.handler_id
  (** Emitted when a request has been made to redo the previously undone
      operation. *)

  method on_remove_tag :
    ?after:bool ->
    callback:
      (tag:Text_tag.text_tag_t ->
      start:Raw.Text_iter.t ->
      end_:Raw.Text_iter.t ->
      unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** Emitted to remove all occurrences of [tag] from a range of text in a
      [GtkTextBuffer].

      Removal actually occurs in the default handler.

      Note that if your handler runs before the default handler it must not
      invalidate the [start] and [end] iters (or has to revalidate them).

      See also: [Gtk.TextBuffer.remove_tag].

      [start] and [end_] are only valid until the handler returns. Using them
      after that raises [Failure]. To keep one, use the [copy] function of its
      module. *)

  method on_undo :
    ?after:bool -> callback:(unit -> unit) -> unit -> Gobject.Signal.handler_id
  (** Emitted when a request has been made to undo the previous operation or set
      of operations that have been grouped together. *)

  (** {2:methods Methods} *)

  method add_mark : text_mark_t -> Raw.Text_iter.t -> unit
  (** Adds the mark at position [where].

      The mark must not be added to another buffer, and if its name is not
      [None] then there must not be another mark in the buffer with the same
      name.

      Emits the [Gtk.TextBuffer::mark-set] signal as notification of the mark's
      initial placement. *)

  method add_selection_clipboard : Ocgdk.Clipboard.clipboard_t -> unit
  (** Adds [clipboard] to the list of clipboards in which the selection contents
      of [buffer] are available.

      In most cases, [clipboard] will be the [GdkClipboard] returned by
      [Gtk.Widget.get_primary_clipboard] for a view of [buffer]. *)

  method apply_tag :
    Text_tag.text_tag_t -> Raw.Text_iter.t -> Raw.Text_iter.t -> unit
  (** Emits the “apply-tag” signal on [buffer].

      The default handler for the signal applies [tag] to the given range.
      [start] and [end] do not have to be in order. *)

  method apply_tag_by_name :
    string -> Raw.Text_iter.t -> Raw.Text_iter.t -> unit
  (** Emits the “apply-tag” signal on [buffer].

      Calls [Gtk.TextTagTable.lookup] on the buffer’s tag table to get a
      [GtkTextTag], then calls [Gtk.TextBuffer.apply_tag]. *)

  method backspace : Raw.Text_iter.t -> bool -> bool -> bool
  (** Performs the appropriate action as if the user hit the delete key with the
      cursor at the position specified by [iter].

      In the normal case a single character will be deleted, but when combining
      accents are involved, more than one character can be deleted, and when
      precomposed character and accent combinations are involved, less than one
      character will be deleted.

      Because the buffer is modified, all outstanding iterators become invalid
      after calling this function; however, the [iter] will be re-initialized to
      point to the location where text was deleted. *)

  method begin_irreversible_action : unit -> unit
  (** Denotes the beginning of an action that may not be undone.

      This will cause any previous operations in the undo/redo queue to be
      cleared.

      This should be paired with a call to
      [Gtk.TextBuffer.end_irreversible_action] after the irreversible action has
      completed.

      You may nest calls to [gtk_text_buffer_begin_irreversible_action ()] and
      [gtk_text_buffer_end_irreversible_action ()] pairs. *)

  method begin_user_action : unit -> unit
  (** Called to indicate that the buffer operations between here and a call to
      [gtk_text_buffer_end_user_action ()] are part of a single user-visible
      operation.

      The operations between [gtk_text_buffer_begin_user_action ()] and
      [gtk_text_buffer_end_user_action ()] can then be grouped when creating an
      undo stack. [GtkTextBuffer] maintains a count of calls to
      [gtk_text_buffer_begin_user_action ()] that have not been closed with a
      call to [gtk_text_buffer_end_user_action ()], and emits the
      “begin-user-action” and “end-user-action” signals only for the outermost
      pair of calls. This allows you to build user actions from other user
      actions.

      The “interactive” buffer mutation functions, such as
      [Gtk.TextBuffer.insert_interactive], automatically call begin/end user
      action around the buffer operations they perform, so there's no need to
      add extra calls if you user action consists solely of a single call to one
      of those functions. *)

  method copy_clipboard : Ocgdk.Clipboard.clipboard_t -> unit
  (** Copies the currently-selected text to a clipboard. *)

  method create_child_anchor :
    Raw.Text_iter.t -> Text_child_anchor.text_child_anchor_t
  (** Creates and inserts a child anchor.

      This is a convenience function which simply creates a child anchor with
      [Gtk.TextChildAnchor.new] and inserts it into the buffer with
      [Gtk.TextBuffer.insert_child_anchor].

      The new anchor is owned by the buffer; no reference count is returned to
      the caller of this function. *)

  method create_mark : string option -> Raw.Text_iter.t -> bool -> text_mark_t
  (** Creates a mark at position [where].

      If [mark_name] is [None], the mark is anonymous; otherwise, the mark can
      be retrieved by name using [Gtk.TextBuffer.get_mark]. If a mark has left
      gravity, and text is inserted at the mark’s current location, the mark
      will be moved to the left of the newly-inserted text. If the mark has
      right gravity ([left_gravity] = [false]), the mark will end up on the
      right of newly-inserted text. The standard left-to-right cursor is a mark
      with right gravity (when you type, the cursor stays on the right side of
      the text you’re typing).

      The caller of this function does not own a reference to the returned
      [GtkTextMark], so you can ignore the return value if you like. Marks are
      owned by the buffer and go away when the buffer does.

      Emits the [Gtk.TextBuffer::mark-set] signal as notification of the mark's
      initial placement. *)

  method cut_clipboard : Ocgdk.Clipboard.clipboard_t -> bool -> unit
  (** Copies the currently-selected text to a clipboard, then deletes said text
      if it’s editable. *)

  method delete : Raw.Text_iter.t -> Raw.Text_iter.t -> unit
  (** Deletes text between [start] and [end].

      The order of [start] and [end] is not actually relevant;
      [gtk_text_buffer_delete ()] will reorder them.

      This function actually emits the “delete-range” signal, and the default
      handler of that signal deletes the text. Because the buffer is modified,
      all outstanding iterators become invalid after calling this function;
      however, the [start] and [end] will be re-initialized to point to the
      location where text was deleted. *)

  method delete_interactive : Raw.Text_iter.t -> Raw.Text_iter.t -> bool -> bool
  (** Deletes all editable text in the given range.

      Calls [Gtk.TextBuffer.delete] for each editable sub-range of
      \[[start],[end]). [start] and [end] are revalidated to point to the
      location of the last deleted range, or left untouched if no text was
      deleted. *)

  method delete_mark : text_mark_t -> unit
  (** Deletes [mark], so that it’s no longer located anywhere in the buffer.

      Removes the reference the buffer holds to the mark, so if you haven’t
      called [g_object_ref ()] on the mark, it will be freed. Even if the mark
      isn’t freed, most operations on [mark] become invalid, until it gets added
      to a buffer again with [Gtk.TextBuffer.add_mark]. Use
      [Gtk.TextMark.get_deleted] to find out if a mark has been removed from its
      buffer.

      The [Gtk.TextBuffer::mark-deleted] signal will be emitted as notification
      after the mark is deleted. *)

  method delete_mark_by_name : string -> unit
  (** Deletes the mark named [name]; the mark must exist.

      See [Gtk.TextBuffer.delete_mark] for details. *)

  method delete_selection : bool -> bool -> bool
  (** Deletes the range between the “insert” and “selection_bound” marks, that
      is, the currently-selected text.

      If [interactive] is [true], the editability of the selection will be
      considered (users can’t delete uneditable text). *)

  method end_irreversible_action : unit -> unit
  (** Denotes the end of an action that may not be undone.

      This will cause any previous operations in the undo/redo queue to be
      cleared.

      This should be called after completing modifications to the text buffer
      after [Gtk.TextBuffer.begin_irreversible_action] was called.

      You may nest calls to [gtk_text_buffer_begin_irreversible_action ()] and
      [gtk_text_buffer_end_irreversible_action ()] pairs. *)

  method end_user_action : unit -> unit
  (** Ends a user-visible operation.

      Should be paired with a call to [Gtk.TextBuffer.begin_user_action]. See
      that function for a full explanation. *)

  method get_can_redo : unit -> bool
  (** Gets whether there is a redoable action in the history. *)

  method get_can_undo : unit -> bool
  (** Gets whether there is an undoable action in the history. *)

  method get_char_count : unit -> int
  (** Gets the number of characters in the buffer.

      Note that characters and bytes are not the same, you can’t e.g. expect the
      contents of the buffer in string form to be this many bytes long.

      The character count is cached, so this function is very fast. *)

  method get_enable_undo : unit -> bool
  (** Gets whether the buffer is saving modifications to the buffer to allow for
      undo and redo actions.

      See [Gtk.TextBuffer.begin_irreversible_action] and
      [Gtk.TextBuffer.end_irreversible_action] to create changes to the buffer
      that cannot be undone. *)

  method get_has_selection : unit -> bool
  (** Indicates whether the buffer has some text currently selected. *)

  method get_insert : unit -> text_mark_t
  (** Returns the mark that represents the cursor (insertion point).

      Equivalent to calling [Gtk.TextBuffer.get_mark] to get the mark named
      “insert”, but very slightly more efficient, and involves less typing. *)

  method get_line_count : unit -> int
  (** Obtains the number of lines in the buffer.

      This value is cached, so the function is very fast. *)

  method get_mark : string -> text_mark_t option
  (** Returns the mark named [name] in buffer [buffer], or [None] if no such
      mark exists in the buffer. *)

  method get_max_undo_levels : unit -> int
  (** Gets the maximum number of undo levels to perform.

      If 0, unlimited undo actions may be performed. Note that this may have a
      memory usage impact as it requires storing an additional copy of the
      inserted or removed text within the text buffer. *)

  method get_modified : unit -> bool
  (** Indicates whether the buffer has been modified since the last call to
      [Gtk.TextBuffer.set_modified] set the modification flag to [false].

      Used for example to enable a “save” function in a text editor. *)

  method get_selection_bound : unit -> text_mark_t
  (** Returns the mark that represents the selection bound.

      Equivalent to calling [Gtk.TextBuffer.get_mark] to get the mark named
      “selection_bound”, but very slightly more efficient, and involves less
      typing.

      The currently-selected text in [buffer] is the region between the
      “selection_bound” and “insert” marks. If “selection_bound” and “insert”
      are in the same place, then there is no current selection.
      [Gtk.TextBuffer.get_selection_bounds] is another convenient function for
      handling the selection, if you just want to know whether there’s a
      selection and what its bounds are. *)

  method get_selection_content :
    unit -> Ocgdk.Content_provider.content_provider_t
  (** Get a content provider for this buffer.

      It can be used to make the content of [buffer] available in a
      [GdkClipboard], see [Gdk.Clipboard.set_content]. *)

  method get_slice : Raw.Text_iter.t -> Raw.Text_iter.t -> bool -> string
  (** Returns the text in the range \[[start],[end]).

      Excludes undisplayed text (text marked with tags that set the invisibility
      attribute) if [include_hidden_chars] is [false]. The returned string
      includes a 0xFFFC character whenever the buffer contains embedded images,
      so byte and character indexes into the returned string do correspond to
      byte and character indexes into the buffer. Contrast with
      [Gtk.TextBuffer.get_text]. Note that 0xFFFC can occur in normal text as
      well, so it is not a reliable indicator that a paintable or widget is in
      the buffer. *)

  method get_tag_table : unit -> Text_tag_table.text_tag_table_t
  (** Get the [GtkTextTagTable] associated with this buffer. *)

  method get_text : Raw.Text_iter.t -> Raw.Text_iter.t -> bool -> string
  (** Returns the text in the range \[[start],[end]).

      Excludes undisplayed text (text marked with tags that set the invisibility
      attribute) if [include_hidden_chars] is [false]. Does not include
      characters representing embedded images, so byte and character indexes
      into the returned string do not correspond to byte and character indexes
      into the buffer. Contrast with [Gtk.TextBuffer.get_slice]. *)

  method insert : Raw.Text_iter.t -> string -> unit
  (** Inserts [len] bytes of [text] at position [iter].

      If [len] is -1, [text] must be nul-terminated and will be inserted in its
      entirety. Emits the “insert-text” signal; insertion actually occurs in the
      default handler for the signal. [iter] is invalidated when insertion
      occurs (because the buffer contents change), but the default signal
      handler revalidates it to point to the end of the inserted text. *)

  method insert_at_cursor : string -> unit
  (** Inserts [text] in [buffer].

      Simply calls [Gtk.TextBuffer.insert], using the current cursor position as
      the insertion point. *)

  method insert_child_anchor :
    Raw.Text_iter.t -> Text_child_anchor.text_child_anchor_t -> unit
  (** Inserts a child widget anchor into the text buffer at [iter].

      The anchor will be counted as one character in character counts, and when
      obtaining the buffer contents as a string, will be represented by the
      Unicode “object replacement character” 0xFFFC. Note that the “slice”
      variants for obtaining portions of the buffer as a string include this
      character for child anchors, but the “text” variants do not. E.g. see
      [Gtk.TextBuffer.get_slice] and [Gtk.TextBuffer.get_text].

      Consider [Gtk.TextBuffer.create_child_anchor] as a more convenient
      alternative to this function. The buffer will add a reference to the
      anchor, so you can unref it after insertion. *)

  method insert_interactive : Raw.Text_iter.t -> string -> bool -> bool
  (** Inserts [text] in [buffer].

      Like [Gtk.TextBuffer.insert], but the insertion will not occur if [iter]
      is at a non-editable location in the buffer. Usually you want to prevent
      insertions at ineditable locations if the insertion results from a user
      action (is interactive).

      [default_editable] indicates the editability of text that doesn't have a
      tag affecting editability applied to it. Typically the result of
      [Gtk.TextView.get_editable] is appropriate here. *)

  method insert_interactive_at_cursor : string -> bool -> bool
  (** Inserts [text] in [buffer].

      Calls [Gtk.TextBuffer.insert_interactive] at the cursor position.

      [default_editable] indicates the editability of text that doesn't have a
      tag affecting editability applied to it. Typically the result of
      [Gtk.TextView.get_editable] is appropriate here. *)

  method insert_markup : Raw.Text_iter.t -> string -> unit
  (** Inserts the text in [markup] at position [iter].

      [markup] will be inserted in its entirety and must be nul-terminated and
      valid UTF-8. Emits the [Gtk.TextBuffer::insert-text] signal, possibly
      multiple times; insertion actually occurs in the default handler for the
      signal. [iter] will point to the end of the inserted text on return. *)

  method insert_paintable :
    Raw.Text_iter.t -> Ocgdk.Paintable.paintable_t -> unit
  (** Inserts an image into the text buffer at [iter].

      The image will be counted as one character in character counts, and when
      obtaining the buffer contents as a string, will be represented by the
      Unicode “object replacement character” 0xFFFC. Note that the “slice”
      variants for obtaining portions of the buffer as a string include this
      character for paintable, but the “text” variants do not. e.g. see
      [Gtk.TextBuffer.get_slice] and [Gtk.TextBuffer.get_text]. *)

  method insert_range :
    Raw.Text_iter.t -> Raw.Text_iter.t -> Raw.Text_iter.t -> unit
  (** Copies text, tags, and paintables between [start] and [end] and inserts
      the copy at [iter].

      The order of [start] and [end] doesn’t matter.

      Used instead of simply getting/inserting text because it preserves images
      and tags. If [start] and [end] are in a different buffer from [buffer],
      the two buffers must share the same tag table.

      Implemented via emissions of the ::insert-text and ::apply-tag signals, so
      expect those. *)

  method insert_range_interactive :
    Raw.Text_iter.t -> Raw.Text_iter.t -> Raw.Text_iter.t -> bool -> bool
  (** Copies text, tags, and paintables between [start] and [end] and inserts
      the copy at [iter].

      Same as [Gtk.TextBuffer.insert_range], but does nothing if the insertion
      point isn’t editable. The [default_editable] parameter indicates whether
      the text is editable at [iter] if no tags enclosing [iter] affect
      editability. Typically the result of [Gtk.TextView.get_editable] is
      appropriate here. *)

  method move_mark : text_mark_t -> Raw.Text_iter.t -> unit
  (** Moves [mark] to the new location [where].

      Emits the [Gtk.TextBuffer::mark-set] signal as notification of the move.
  *)

  method move_mark_by_name : string -> Raw.Text_iter.t -> unit
  (** Moves the mark named [name] (which must exist) to location [where].

      See [Gtk.TextBuffer.move_mark] for details. *)

  method paste_clipboard :
    Ocgdk.Clipboard.clipboard_t -> Raw.Text_iter.t option -> bool -> unit
  (** Pastes the contents of a clipboard.

      If [override_location] is [None], the pasted text will be inserted at the
      cursor position, or the buffer selection will be replaced if the selection
      is non-empty.

      Note: pasting is asynchronous, that is, we’ll ask for the paste data and
      return, and at some point later after the main loop runs, the paste data
      will be inserted. *)

  method place_cursor : Raw.Text_iter.t -> unit
  (** This function moves the “insert” and “selection_bound” marks
      simultaneously.

      If you move them to the same place in two steps with
      [Gtk.TextBuffer.move_mark], you will temporarily select a region in
      between their old and new locations, which can be pretty inefficient since
      the temporarily-selected region will force stuff to be recalculated. This
      function moves them as a unit, which can be optimized. *)

  method redo : unit -> unit
  (** Redoes the next redoable action on the buffer, if there is one. *)

  method remove_all_tags : Raw.Text_iter.t -> Raw.Text_iter.t -> unit
  (** Removes all tags in the range between [start] and [end].

      Be careful with this function; it could remove tags added in code
      unrelated to the code you’re currently writing. That is, using this
      function is probably a bad idea if you have two or more unrelated code
      sections that add tags. *)

  method remove_commit_notify : int -> unit
  (** Removes the [GtkTextBufferCommitNotify] handler previously registered with
      [Gtk.TextBuffer.add_commit_notify].

      This may result in the [user_data_destroy] being called that was passed
      when registering the commit notify functions. *)

  method remove_selection_clipboard : Ocgdk.Clipboard.clipboard_t -> unit
  (** Removes a [GdkClipboard] added with
      [Gtk.TextBuffer.add_selection_clipboard] *)

  method remove_tag :
    Text_tag.text_tag_t -> Raw.Text_iter.t -> Raw.Text_iter.t -> unit
  (** Emits the “remove-tag” signal.

      The default handler for the signal removes all occurrences of [tag] from
      the given range. [start] and [end] don’t have to be in order. *)

  method remove_tag_by_name :
    string -> Raw.Text_iter.t -> Raw.Text_iter.t -> unit
  (** Emits the “remove-tag” signal.

      Calls [Gtk.TextTagTable.lookup] on the buffer’s tag table to get a
      [GtkTextTag], then calls [Gtk.TextBuffer.remove_tag]. *)

  method select_range : Raw.Text_iter.t -> Raw.Text_iter.t -> unit
  (** This function moves the “insert” and “selection_bound” marks
      simultaneously.

      If you move them in two steps with [Gtk.TextBuffer.move_mark], you will
      temporarily select a region in between their old and new locations, which
      can be pretty inefficient since the temporarily-selected region will force
      stuff to be recalculated. This function moves them as a unit, which can be
      optimized. *)

  method set_enable_undo : bool -> unit
  (** Sets whether or not to enable undoable actions in the text buffer.

      Undoable actions in this context are changes to the text content of the
      buffer. Changes to tags and marks are not tracked.

      If enabled, the user will be able to undo the last number of actions up to
      [Gtk.TextBuffer.get_max_undo_levels].

      See [Gtk.TextBuffer.begin_irreversible_action] and
      [Gtk.TextBuffer.end_irreversible_action] to create changes to the buffer
      that cannot be undone. *)

  method set_max_undo_levels : int -> unit
  (** Sets the maximum number of undo levels to perform.

      If 0, unlimited undo actions may be performed. Note that this may have a
      memory usage impact as it requires storing an additional copy of the
      inserted or removed text within the text buffer. *)

  method set_modified : bool -> unit
  (** Used to keep track of whether the buffer has been modified since the last
      time it was saved.

      Whenever the buffer is saved to disk, call
      [gtk_text_buffer_set_modified (@buffer, FALSE)]. When the buffer is
      modified, it will automatically toggle on the modified bit again. When the
      modified bit flips, the buffer emits the
      [Gtk.TextBuffer::modified-changed] signal. *)

  method set_text : string -> unit
  (** Deletes current contents of [buffer], and inserts [text] instead. This is
      automatically marked as an irreversible action in the undo stack. If you
      wish to mark this action as part of a larger undo operation, call
      [TextBuffer.delete] and [TextBuffer.insert] directly instead.

      If [len] is -1, [text] must be nul-terminated. [text] must be valid UTF-8.
  *)

  method undo : unit -> unit
  (** Undoes the last undoable action on the buffer, if there is one. *)

  (** {2:properties Properties} *)

  method cursor_position : int
  (** The position of the insert mark.

      This is an offset from the beginning of the buffer. It is useful for
      getting notified when the cursor moves. *)

  (** {2:conversions Conversions} *)

  method as_text_buffer : Raw.Text_buffer.t
end

(** {b The methods, signals and properties of a [TextMark].}

    Marks a position in a [GtkTextbuffer] that is preserved across
    modifications.

    You may wish to begin by reading the text widget conceptual overview, which
    gives an overview of all the objects and data types related to the text
    widget and how they work together.

    A [GtkTextMark] is like a bookmark in a text buffer; it preserves a position
    in the text. You can convert the mark to an iterator using
    [Gtk.TextBuffer.get_iter_at_mark]. Unlike iterators, marks remain valid
    across buffer mutations, because their behavior is defined when text is
    inserted or deleted. When text containing a mark is deleted, the mark
    remains in the position originally occupied by the deleted text. When text
    is inserted at a mark, a mark with “left gravity” will be moved to the
    beginning of the newly-inserted text, and a mark with “right gravity” will
    be moved to the end.

    Note that “left” and “right” here refer to logical direction (left is the
    toward the start of the buffer); in some languages such as Hebrew the
    logically-leftmost text is not actually on the left when displayed.

    Marks are reference counted, but the reference count only controls the
    validity of the memory; marks can be deleted from the buffer at any time
    with
    {{!Ocgtk.Text_buffer.class-type-text_buffer_t.method-delete_mark}[Gtk.TextBuffer.delete_mark]}.
    Once deleted from the buffer, a mark is essentially useless.

    Marks optionally have names; these can be convenient to avoid passing the
    [GtkTextMark] object around.

    Marks are typically created using the
    {{!Ocgtk.Text_buffer.class-type-text_buffer_t.method-create_mark}[Gtk.TextBuffer.create_mark]}
    function. *)
and text_mark_t = object
  (** {2:methods Methods} *)

  method get_buffer : unit -> text_buffer_t option
  (** Gets the buffer this mark is located inside.

      Returns [None] if the mark is deleted. *)

  method get_deleted : unit -> bool
  (** Returns [true] if the mark has been removed from its buffer.

      See [Gtk.TextBuffer.add_mark] for a way to add it to a buffer again. *)

  method get_left_gravity : unit -> bool
  (** Determines whether the mark has left gravity. *)

  method get_name : unit -> string option
  (** Returns the mark name.

      Returns [None] for anonymous marks. *)

  method get_visible : unit -> bool
  (** Returns [true] if the mark is visible.

      A cursor is displayed for visible marks. *)

  method set_visible : bool -> unit
  (** Sets the visibility of [mark].

      The insertion point is normally visible, i.e. you can see it as a vertical
      bar. Also, the text widget uses a visible mark to indicate where a drop
      will occur when dragging-and-dropping text. Most other marks are not
      visible.

      Marks are not visible by default. *)

  (** {2:conversions Conversions} *)

  method as_text_mark : Raw.Text_mark.t
end

(** Wraps a raw handle of {!Ocgtk.Raw.Text_buffer.t}. *)
class text_buffer : Raw.Text_buffer.t -> text_buffer_t
(** Wraps a raw handle of {!Ocgtk.Raw.Text_mark.t}. *)

and text_mark : Raw.Text_mark.t -> text_mark_t

val new_ : Text_tag_table.text_tag_table_t option -> text_buffer_t
(** Creates a new text buffer. *)

val new_ : string option -> bool -> text_mark_t
(** Creates a text mark.

    Add it to a buffer using
    {{!Ocgtk.Text_buffer.class-type-text_buffer_t.method-add_mark}[Gtk.TextBuffer.add_mark]}.
    If [name] is [None], the mark is anonymous; otherwise, the mark can be
    retrieved by name using
    {{!Ocgtk.Text_buffer.class-type-text_buffer_t.method-get_mark}[Gtk.TextBuffer.get_mark]}.
    If a mark has left gravity, and text is inserted at the mark’s current
    location, the mark will be moved to the left of the newly-inserted text. If
    the mark has right gravity ([left_gravity] = [false]), the mark will end up
    on the right of newly-inserted text. The standard left-to-right cursor is a
    mark with right gravity (when you type, the cursor stays on the right side
    of the text you’re typing). *)
