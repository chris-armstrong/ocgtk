(* GENERATED CODE - DO NOT EDIT *)
(* LayoutIter, a member of the cyclic module Layout_and__layout_iter_and__layout_line *)

(** A [PangoLayoutIter] can be used to iterate over the visual extents of a
    [PangoLayout].

    To obtain a [PangoLayoutIter], use
    {{!Ocpango.Raw.Layout.val-get_iter}[Pango.Layout.get_iter]}.

    The [PangoLayoutIter] structure is opaque, and has no user-visible fields.

    Layer 2 code can use {!Ocpango.Layout_iter}, with the same [t]. *)

include module type of struct
  include Layout_and__layout_iter_and__layout_line.Layout_iter
end
