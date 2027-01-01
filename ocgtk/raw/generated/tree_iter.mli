(* GENERATED CODE - DO NOT EDIT *)
(* TreeIter: TreeIter *)

(** The [GtkTreeIter] is the primary structure for accessing a [GtkTreeModel].
    Models are expected to put a unique integer in the [stamp] member, and put
    model-specific data in the three [user_data] members.

    Layer 2 code can use {!Ocgtk.Tree_iter}, with the same [t]. *)

type t = [ `gtk_tree_iter ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gtk_tree_iter_get_type"

(* Methods *)
(* Fields *)

external stamp : t -> int = "ml_gtk_tree_iter_field_get_stamp"
(** a unique stamp to catch invalid iterators *)

external copy : t -> t = "ml_gtk_tree_iter_field_copy"
(** A new record with the same contents. Changing it doesn't change the
    original. *)
