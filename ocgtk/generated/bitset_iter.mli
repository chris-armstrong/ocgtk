(* GENERATED CODE - DO NOT EDIT *)

(** Iterates over the elements of a {{!Ocgtk.Bitset}[Gtk.Bitset]}.

    `GtkBitSetIter is an opaque, stack-allocated struct.

    Before a [GtkBitsetIter] can be used, it needs to be initialized with
    [Gtk.BitsetIter.init_first], [Gtk.BitsetIter.init_last] or
    [Gtk.BitsetIter.init_at].

    The same type and functions as {!Ocgtk.Raw.Bitset_iter}. *)

include module type of struct
  include Raw.Bitset_iter
end
