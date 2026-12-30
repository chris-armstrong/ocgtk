(* GENERATED CODE - DO NOT EDIT *)

(** A set of unsigned integers.

    Another name for this data structure is “bitmap”.

    The current implementation is based on
    {{:https://roaringbitmap.org/}roaring bitmaps}.

    A bitset allows adding a set of integers and provides support for set
    operations like unions, intersections and checks for equality or if a value
    is contained in the set. [GtkBitset] also contains various functions to
    query metadata about the bitset, such as the minimum or maximum values or
    its size.

    The fastest way to iterate values in a bitset is
    {{!Ocgtk.Bitset_iter}[Gtk.BitsetIter]}.

    The main use case for [GtkBitset] is implementing complex selections for
    {{!Ocgtk.Selection_model.class-type-selection_model_t}[Gtk.SelectionModel]}.

    The same type and functions as {!Ocgtk.Raw.Bitset}. *)

include module type of struct
  include Raw.Bitset
end
