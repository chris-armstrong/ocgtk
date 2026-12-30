(* GENERATED CODE - DO NOT EDIT *)
(* GlyphItemIter: GlyphItemIter *)

(** A [PangoGlyphItemIter] is an iterator over the clusters in a
    [PangoGlyphItem].

    The {i forward direction} of the iterator is the logical direction of text.
    That is, with increasing [start_index] and [start_char] values. If
    [glyph_item] is right-to-left (that is, if
    [glyph_item->item->analysis.level] is odd), then [start_glyph] decreases as
    the iterator moves forward. Moreover, in right-to-left cases, [start_glyph]
    is greater than [end_glyph].

    An iterator should be initialized using either
    {{!Ocpango.Raw.Glyph_item_iter.val-init_start}[pango_glyph_item_iter_init_start
                                                   ()]} or
    {{!Ocpango.Raw.Glyph_item_iter.val-init_end}[pango_glyph_item_iter_init_end
                                                 ()]}, for forward and backward
    iteration respectively, and walked over using any desired mixture of
    {{!Ocpango.Raw.Glyph_item_iter.val-next_cluster}[pango_glyph_item_iter_next_cluster
                                                     ()]} and
    {{!Ocpango.Raw.Glyph_item_iter.val-prev_cluster}[pango_glyph_item_iter_prev_cluster
                                                     ()]}.

    A common idiom for doing a forward iteration over the clusters is:

    {[
    PangoGlyphItemIter cluster_iter;
    gboolean have_cluster;

    for (have_cluster = pango_glyph_item_iter_init_start (&cluster_iter,
                                                          glyph_item, text);
         have_cluster;
         have_cluster = pango_glyph_item_iter_next_cluster (&cluster_iter))
    {
      ...
    }
    ]}

    Note that [text] is the start of the text for layout, which is then indexed
    by [glyph_item->item->offset] to get to the text of [glyph_item]. The
    [start_index] and [end_index] values can directly index into [text]. The
    [start_glyph], [end_glyph], [start_char], and [end_char] values however are
    zero-based for the [glyph_item]. For each cluster, the item pointed at by
    the start variables is included in the cluster while the one pointed at by
    end variables is not.

    None of the members of a [PangoGlyphItemIter] should be modified manually.

    Layer 2 code can use {!Ocpango.Glyph_item_iter}, with the same [t]. *)

type t = [ `pango_glyph_item_iter ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_pango_glyph_item_iter_get_type"

(* Methods *)

external prev_cluster : t -> bool = "ml_pango_glyph_item_iter_prev_cluster"
(** Moves the iterator to the preceding cluster in the glyph item. See
    [PangoGlyphItemIter] for details of cluster orders. *)

external next_cluster : t -> bool = "ml_pango_glyph_item_iter_next_cluster"
(** Advances the iterator to the next cluster in the glyph item.

    See [PangoGlyphItemIter] for details of cluster orders. *)

external init_start : t -> Glyph_item.t -> string -> bool
  = "ml_pango_glyph_item_iter_init_start"
(** Initializes a [PangoGlyphItemIter] structure to point to the first cluster
    in a glyph item.

    See [PangoGlyphItemIter] for details of cluster orders. *)

external init_end : t -> Glyph_item.t -> string -> bool
  = "ml_pango_glyph_item_iter_init_end"
(** Initializes a [PangoGlyphItemIter] structure to point to the last cluster in
    a glyph item.

    See [PangoGlyphItemIter] for details of cluster orders. *)

(* Fields *)

external start_glyph : t -> int
  = "ml_pango_glyph_item_iter_field_get_start_glyph"
(** The field [start_glyph]. *)

external start_index : t -> int
  = "ml_pango_glyph_item_iter_field_get_start_index"
(** The field [start_index]. *)

external start_char : t -> int = "ml_pango_glyph_item_iter_field_get_start_char"
(** The field [start_char]. *)

external end_glyph : t -> int = "ml_pango_glyph_item_iter_field_get_end_glyph"
(** The field [end_glyph]. *)

external end_index : t -> int = "ml_pango_glyph_item_iter_field_get_end_index"
(** The field [end_index]. *)

external end_char : t -> int = "ml_pango_glyph_item_iter_field_get_end_char"
(** The field [end_char]. *)
