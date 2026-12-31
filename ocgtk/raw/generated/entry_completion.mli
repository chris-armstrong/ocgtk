(* GENERATED CODE - DO NOT EDIT *)
(* EntryCompletion: EntryCompletion *)

(** [GtkEntryCompletion] is an auxiliary object to provide completion
    functionality for [GtkEntry].

    It implements the {{!Ocgtk.Raw.Cell_layout}[Gtk.CellLayout]} interface, to
    allow the user to add extra cells to the [GtkTreeView] with completion
    matches.

    “Completion functionality” means that when the user modifies the text in the
    entry, [GtkEntryCompletion] checks which rows in the model match the current
    content of the entry, and displays a list of matches. By default, the
    matching is done by comparing the entry text case-insensitively against the
    text column of the model (see
    {{!Ocgtk.Raw.Entry_completion.val-set_text_column}[Gtk.EntryCompletion.set_text_column]}),
    but this can be overridden with a custom match function (see
    [Gtk.EntryCompletion.set_match_func]).

    When the user selects a completion, the content of the entry is updated. By
    default, the content of the entry is replaced by the text column of the
    model, but this can be overridden by connecting to the
    {{!Ocgtk.Raw.Entry_completion.val-on_match_selected}[Gtk.EntryCompletion::match-selected]}
    signal and updating the entry in the signal handler. Note that you should
    return [true] from the signal handler to suppress the default behaviour.

    To add completion functionality to an entry, use
    {{!Ocgtk.Raw.Entry.val-set_completion}[Gtk.Entry.set_completion]}.

    [GtkEntryCompletion] uses a
    {{!Ocgtk.Raw.Tree_model_filter}[Gtk.TreeModelFilter]} model to represent the
    subset of the entire model that is currently matching. While the
    [GtkEntryCompletion] signals
    {{!Ocgtk.Raw.Entry_completion.val-on_match_selected}[Gtk.EntryCompletion::match-selected]}
    and
    {{!Ocgtk.Raw.Entry_completion.val-on_cursor_on_match}[Gtk.EntryCompletion::cursor-on-match]}
    take the original model and an iter pointing to that model as arguments,
    other callbacks and signals (such as [GtkCellLayoutDataFunc] or
    [Gtk.CellArea::apply-attributes)] will generally take the filter model as
    argument. As long as you are only calling [Gtk.TreeModel.get], this will
    make no difference to you. If for some reason, you need the original model,
    use
    {{!Ocgtk.Raw.Tree_model_filter.val-get_model}[Gtk.TreeModelFilter.get_model]}.
    Don’t forget to use
    {{!Ocgtk.Raw.Tree_model_filter.val-convert_iter_to_child_iter}[Gtk.TreeModelFilter.convert_iter_to_child_iter]}
    to obtain a matching iter.

    The class built on this module is in {!Ocgtk.Entry_completion}. *)

type t = [ `entry_completion | `object_ ] Gobject.obj

external gtype : unit -> Gobject.Type.t = "ml_gtk_entry_completion_get_type"

external new_ : unit -> t = "ml_gtk_entry_completion_new"
(** Creates a new [GtkEntryCompletion] object. *)

external new_with_area :
  Cell_area_and__cell_area_context_and__cell_layout.Cell_area.t -> t
  = "ml_gtk_entry_completion_new_with_area"
(** Creates a new [GtkEntryCompletion] object using the specified [area].

    The [GtkCellArea] is used to layout cells in the underlying
    [GtkTreeViewColumn] for the drop-down menu. *)

(* Methods *)

external set_text_column : t -> int -> unit
  = "ml_gtk_entry_completion_set_text_column"
(** Convenience function for setting up the most used case of this code: a
    completion list with just strings.

    This function will set up [completion] to have a list displaying all (and
    just) strings in the completion list, and to get those strings from [column]
    in the model of [completion].

    This functions creates and adds a [GtkCellRendererText] for the selected
    column. If you need to set the text column, but don't want the cell
    renderer, use [g_object_set ()] to set the
    {{!Ocgtk.Raw.Entry_completion.val-get_text_column}[Gtk.EntryCompletion:text-column]}
    property directly. *)

external set_popup_single_match : t -> bool -> unit
  = "ml_gtk_entry_completion_set_popup_single_match"
(** Sets whether the completion popup window will appear even if there is only a
    single match.

    You may want to set this to [false] if you are using
    {{!Ocgtk.Raw.Entry_completion.val-get_inline_completion}[Gtk.EntryCompletion:inline-completion]}.
*)

external set_popup_set_width : t -> bool -> unit
  = "ml_gtk_entry_completion_set_popup_set_width"
(** Sets whether the completion popup window will be resized to be the same
    width as the entry. *)

external set_popup_completion : t -> bool -> unit
  = "ml_gtk_entry_completion_set_popup_completion"
(** Sets whether the completions should be presented in a popup window. *)

external set_model : t -> Tree_model.t option -> unit
  = "ml_gtk_entry_completion_set_model"
(** Sets the model for a [GtkEntryCompletion].

    If [completion] already has a model set, it will remove it before setting
    the new model. If model is [None], then it will unset the model. *)

external set_minimum_key_length : t -> int -> unit
  = "ml_gtk_entry_completion_set_minimum_key_length"
(** Requires the length of the search key for [completion] to be at least
    [length].

    This is useful for long lists, where completing using a small key takes a
    lot of time and will come up with meaningless results anyway (ie, a too
    large dataset). *)

external set_inline_selection : t -> bool -> unit
  = "ml_gtk_entry_completion_set_inline_selection"
(** Sets whether it is possible to cycle through the possible completions inside
    the entry. *)

external set_inline_completion : t -> bool -> unit
  = "ml_gtk_entry_completion_set_inline_completion"
(** Sets whether the common prefix of the possible completions should be
    automatically inserted in the entry. *)

external insert_prefix : t -> unit = "ml_gtk_entry_completion_insert_prefix"
(** Requests a prefix insertion. *)

external get_text_column : t -> int = "ml_gtk_entry_completion_get_text_column"
(** Returns the column in the model of [completion] to get strings from. *)

external get_popup_single_match : t -> bool
  = "ml_gtk_entry_completion_get_popup_single_match"
(** Returns whether the completion popup window will appear even if there is
    only a single match. *)

external get_popup_set_width : t -> bool
  = "ml_gtk_entry_completion_get_popup_set_width"
(** Returns whether the completion popup window will be resized to the width of
    the entry. *)

external get_popup_completion : t -> bool
  = "ml_gtk_entry_completion_get_popup_completion"
(** Returns whether the completions should be presented in a popup window. *)

external get_model : t -> Tree_model.t option
  = "ml_gtk_entry_completion_get_model"
(** Returns the model the [GtkEntryCompletion] is using as data source.

    Returns [None] if the model is unset. *)

external get_minimum_key_length : t -> int
  = "ml_gtk_entry_completion_get_minimum_key_length"
(** Returns the minimum key length as set for [completion]. *)

external get_inline_selection : t -> bool
  = "ml_gtk_entry_completion_get_inline_selection"
(** Returns [true] if inline-selection mode is turned on. *)

external get_inline_completion : t -> bool
  = "ml_gtk_entry_completion_get_inline_completion"
(** Returns whether the common prefix of the possible completions should be
    automatically inserted in the entry. *)

external get_entry :
  t ->
  Event_controller_and__layout_child_and__layout_manager_and__root_and__tooltip_and__widget
  .Widget
  .t = "ml_gtk_entry_completion_get_entry"
(** Gets the entry [completion] has been attached to. *)

external get_completion_prefix : t -> string option
  = "ml_gtk_entry_completion_get_completion_prefix"
(** Get the original text entered by the user that triggered the completion or
    [None] if there’s no completion ongoing. *)

external compute_prefix : t -> string -> string option
  = "ml_gtk_entry_completion_compute_prefix"
(** Computes the common prefix that is shared by all rows in [completion] that
    start with [key].

    If no row matches [key], [None] will be returned. Note that a text column
    must have been set for this function to work, see
    {{!Ocgtk.Raw.Entry_completion.val-set_text_column}[Gtk.EntryCompletion.set_text_column]}
    for details. *)

external complete : t -> unit = "ml_gtk_entry_completion_complete"
(** Requests a completion operation, or in other words a refiltering of the
    current list with completions, using the current key.

    The completion list view will be updated accordingly. *)

(* Properties *)

external get_cell_area :
  t -> Cell_area_and__cell_area_context_and__cell_layout.Cell_area.t
  = "ml_gtk_entry_completion_get_cell_area"
(** The [GtkCellArea] used to layout cell renderers in the treeview column.

    If no area is specified when creating the entry completion with
    {{!Ocgtk.Raw.Entry_completion.val-new_with_area}[Gtk.EntryCompletion.new_with_area]},
    a horizontally oriented {{!Ocgtk.Raw.Cell_area_box}[Gtk.CellAreaBox]} will
    be used. *)

val on_cursor_on_match :
  ?after:bool ->
  t ->
  callback:(model:Tree_model.t -> iter:Tree_iter.t -> bool) ->
  Gobject.Signal.handler_id
(** Emitted when a match from the cursor is on a match of the list.

    The default behaviour is to replace the contents of the entry with the
    contents of the text column in the row pointed to by [iter].

    Note that [model] is the model that was passed to
    {{!Ocgtk.Raw.Entry_completion.val-set_model}[Gtk.EntryCompletion.set_model]}.

    [iter] is only valid until the handler returns. Using it after that raises
    [Failure]. To keep it, use the [copy] function of its module. *)

val on_insert_prefix :
  ?after:bool ->
  t ->
  callback:(prefix:string -> bool) ->
  Gobject.Signal.handler_id
(** Emitted when the inline autocompletion is triggered.

    The default behaviour is to make the entry display the whole prefix and
    select the newly inserted part.

    Applications may connect to this signal in order to insert only a smaller
    part of the [prefix] into the entry - e.g. the entry used in the
    [GtkFileChooser] inserts only the part of the prefix up to the next '/'. *)

val on_match_selected :
  ?after:bool ->
  t ->
  callback:(model:Tree_model.t -> iter:Tree_iter.t -> bool) ->
  Gobject.Signal.handler_id
(** Emitted when a match from the list is selected.

    The default behaviour is to replace the contents of the entry with the
    contents of the text column in the row pointed to by [iter].

    Note that [model] is the model that was passed to
    {{!Ocgtk.Raw.Entry_completion.val-set_model}[Gtk.EntryCompletion.set_model]}.

    [iter] is only valid until the handler returns. Using it after that raises
    [Failure]. To keep it, use the [copy] function of its module. *)

val on_no_matches :
  ?after:bool -> t -> callback:(unit -> unit) -> Gobject.Signal.handler_id
(** Emitted when the filter model has zero number of rows in completion_complete
    method.

    In other words when [GtkEntryCompletion] is out of suggestions. *)
