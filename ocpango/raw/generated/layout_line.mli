(* GENERATED CODE - DO NOT EDIT *)
(* LayoutLine, a member of the cyclic module Layout_and__layout_iter_and__layout_line *)

(** A [PangoLayoutLine] represents one of the lines resulting from laying out a
    paragraph via [PangoLayout].

    [PangoLayoutLine] structures are obtained by calling
    {{!Ocpango.Raw.Layout.val-get_line}[Pango.Layout.get_line]} and are only
    valid until the text, attributes, or settings of the parent [PangoLayout]
    are modified.

    Layer 2 code can use {!Ocpango.Layout_line}, with the same [t]. *)

include module type of struct
  include Layout_and__layout_iter_and__layout_line.Layout_line
end
