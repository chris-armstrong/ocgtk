(** Renders a combobox in a cell

    Its methods, signals and properties are on
    {!class-type-cell_renderer_combo_t}. Its full description is under
    {!section-description}. Its constructors are under {!section-constructors}.
    The functions it is built on are in {!Ocgtk.Raw.Cell_renderer_combo}. *)

(** {1:class Class} *)

(** {b The methods, signals and properties of a [CellRendererCombo].}

    Inherits from:
    {{!Ocgtk.Cell_renderer_text.class-type-cell_renderer_text_t}Ocgtk.Cell_renderer_text}

    Renders a combobox in a cell

    [GtkCellRendererCombo] renders text in a cell like [GtkCellRendererText]
    from which it is derived. But while [GtkCellRendererText] offers a simple
    entry to edit the text, [GtkCellRendererCombo] offers a [GtkComboBox] widget
    to edit the text. The values to display in the combo box are taken from the
    tree model specified in the [GtkCellRendererCombo]:model property.

    The combo cell renderer takes care of adding a text cell renderer to the
    combo box and sets it to display the column specified by its
    [GtkCellRendererCombo]:text-column property. Further properties of the combo
    box can be set in a handler for the [GtkCellRenderer::editing-started]
    signal. *)
class type cell_renderer_combo_t = object
  inherit Cell_renderer_text.cell_renderer_text_t

  (** {2:signals Signals} *)

  method on_changed :
    ?after:bool ->
    callback:(path_string:string -> new_iter:Raw.Tree_iter.t -> unit) ->
    unit ->
    Gobject.Signal.handler_id
  (** This signal is emitted each time after the user selected an item in the
      combo box, either by using the mouse or the arrow keys. Contrary to
      GtkComboBox, GtkCellRendererCombo::changed is not emitted for changes made
      to a selected item in the entry. The argument [new_iter] corresponds to
      the newly selected item in the combo box and it is relative to the
      GtkTreeModel set via the model property on GtkCellRendererCombo.

      Note that as soon as you change the model displayed in the tree view, the
      tree view will immediately cease the editing operating. This means that
      you most probably want to refrain from changing the model until the combo
      cell renderer emits the edited or editing_canceled signal.

      [new_iter] is only valid until the handler returns. Using it after that
      raises [Failure]. To keep it, use the [copy] function of its module. *)

  (** {2:properties Properties} *)

  method has_entry : bool
  (** If [true], the cell renderer will include an entry and allow to enter
      values other than the ones in the popup list. *)

  method set_has_entry : bool -> unit
  (** If [true], the cell renderer will include an entry and allow to enter
      values other than the ones in the popup list. *)

  method model : Tree_model.tree_model_t
  (** Holds a tree model containing the possible values for the combo box. Use
      the text_column property to specify the column holding the values. *)

  method set_model : Tree_model.tree_model_t -> unit
  (** Holds a tree model containing the possible values for the combo box. Use
      the text_column property to specify the column holding the values. *)

  method text_column : int
  (** Specifies the model column which holds the possible values for the combo
      box.

      Note that this refers to the model specified in the model property, not
      the model backing the tree view to which this cell renderer is attached.

      [GtkCellRendererCombo] automatically adds a text cell renderer for this
      column to its combo box. *)

  method set_text_column : int -> unit
  (** Specifies the model column which holds the possible values for the combo
      box.

      Note that this refers to the model specified in the model property, not
      the model backing the tree view to which this cell renderer is attached.

      [GtkCellRendererCombo] automatically adds a text cell renderer for this
      column to its combo box. *)

  (** {2:conversions Conversions} *)

  method as_cell_renderer_combo : Raw.Cell_renderer_combo.t
end

class cell_renderer_combo : Raw.Cell_renderer_combo.t -> cell_renderer_combo_t
(** Wraps a raw handle of {!Ocgtk.Raw.Cell_renderer_combo.t}. *)

(** {1:description Description}

    Renders a combobox in a cell

    [GtkCellRendererCombo] renders text in a cell like [GtkCellRendererText]
    from which it is derived. But while [GtkCellRendererText] offers a simple
    entry to edit the text, [GtkCellRendererCombo] offers a [GtkComboBox] widget
    to edit the text. The values to display in the combo box are taken from the
    tree model specified in the [GtkCellRendererCombo]:model property.

    The combo cell renderer takes care of adding a text cell renderer to the
    combo box and sets it to display the column specified by its
    [GtkCellRendererCombo]:text-column property. Further properties of the combo
    box can be set in a handler for the [GtkCellRenderer::editing-started]
    signal. *)

(** {1:constructors Constructors} *)

val new_ : unit -> cell_renderer_combo_t
(** Creates a new [GtkCellRendererCombo]. Adjust how text is drawn using object
    properties. Object properties can be set globally (with [g_object_set ()]).
    Also, with [GtkTreeViewColumn], you can bind a property to a value in a
    [GtkTreeModel]. For example, you can bind the “text” property on the cell
    renderer to a string value in the model, thus rendering a different string
    in each row of the [GtkTreeView]. *)
