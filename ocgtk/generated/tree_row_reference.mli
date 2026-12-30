(* GENERATED CODE - DO NOT EDIT *)

(** A GtkTreeRowReference tracks model changes so that it always refers to the
    same row (a [GtkTreePath] refers to a position, not a fixed row). Create a
    new GtkTreeRowReference with
    {{!Ocgtk.Tree_row_reference.val-new_}[gtk_tree_row_reference_new ()]}.

    The same type and functions as {!Ocgtk.Raw.Tree_row_reference}, except that
    objects are passed and returned as layer 2 objects. *)

type t = Raw.Tree_row_reference.t

external gtype : unit -> Gobject.Type.t = "ml_gtk_tree_row_reference_get_type"

val new_ : Tree_model.tree_model_t -> Raw.Tree_path.t -> t
(** Creates a row reference based on [path].

    This reference will keep pointing to the node pointed to by [path], so long
    as it exists. Any changes that occur on [model] are propagated, and the path
    is updated appropriately. If [path] isn’t a valid path in [model], then
    [None] is returned. *)

val new_proxy :
  [ `object_ ] Gobject.obj -> Tree_model.tree_model_t -> Raw.Tree_path.t -> t
(** You do not need to use this function.

    Creates a row reference based on [path].

    This reference will keep pointing to the node pointed to by [path], so long
    as it exists. If [path] isn’t a valid path in [model], then [None] is
    returned. However, unlike references created with
    {{!Ocgtk.Tree_row_reference.val-new_}[gtk_tree_row_reference_new ()]}, it
    does not listen to the model for changes. The creator of the row reference
    must do this explicitly using [gtk_tree_row_reference_inserted ()],
    [gtk_tree_row_reference_deleted ()], [gtk_tree_row_reference_reordered ()].

    These functions must be called exactly once per proxy when the corresponding
    signal on the model is emitted. This single call updates all row references
    for that proxy. Since built-in GTK objects like [GtkTreeView] already use
    this mechanism internally, using them as the proxy object will produce
    unpredictable results. Further more, passing the same object as [model] and
    [proxy] doesn’t work for reasons of internal implementation.

    This type of row reference is primarily meant by structures that need to
    carefully monitor exactly when a row reference updates itself, and is not
    generally needed by most applications. *)

external valid : t -> bool = "ml_gtk_tree_row_reference_valid"
(** Returns [true] if the [reference] is non-[None] and refers to a current
    valid path. *)

external get_path : t -> Raw.Tree_path.t option
  = "ml_gtk_tree_row_reference_get_path"
(** Returns a path that the row reference currently points to, or [None] if the
    path pointed to is no longer valid. *)

val get_model : t -> Tree_model.tree_model_t
(** Returns the model that the row reference is monitoring. *)
