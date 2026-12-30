(* GENERATED CODE - DO NOT EDIT *)
(* BitsetIter: BitsetIter *)

(** Iterates over the elements of a {{!Ocgtk.Raw.Bitset}[Gtk.Bitset]}.

    `GtkBitSetIter is an opaque, stack-allocated struct.

    Before a [GtkBitsetIter] can be used, it needs to be initialized with
    [Gtk.BitsetIter.init_first], [Gtk.BitsetIter.init_last] or
    [Gtk.BitsetIter.init_at].

    Layer 2 code can use {!Ocgtk.Bitset_iter}, with the same [t]. *)

type t = [ `gtk_bitset_iter ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gtk_bitset_iter_get_type"

(* Methods *)

external previous : t -> bool * int = "ml_gtk_bitset_iter_previous"
(** Moves [iter] to the previous value in the set.

    If it was already pointing to the first value in the set, [false] is
    returned and [iter] is invalidated. *)

external next : t -> bool * int = "ml_gtk_bitset_iter_next"
(** Moves [iter] to the next value in the set.

    If it was already pointing to the last value in the set, [false] is returned
    and [iter] is invalidated. *)

external is_valid : t -> bool = "ml_gtk_bitset_iter_is_valid"
(** Checks if [iter] points to a valid value. *)

external get_value : t -> int = "ml_gtk_bitset_iter_get_value"
(** Gets the current value that [iter] points to.

    If [iter] is not valid and
    {{!Ocgtk.Raw.Bitset_iter.val-is_valid}[Gtk.BitsetIter.is_valid]} returns
    [false], this function returns 0. *)
