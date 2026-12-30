(* GENERATED CODE - DO NOT EDIT *)

(** The [GtkTreeIter] is the primary structure for accessing a [GtkTreeModel].
    Models are expected to put a unique integer in the [stamp] member, and put
    model-specific data in the three [user_data] members.

    The same type and functions as {!Ocgtk.Raw.Tree_iter}. *)

include module type of struct
  include Raw.Tree_iter
end
