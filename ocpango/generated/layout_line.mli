(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoLayoutLine] represents one of the lines resulting from laying out a
    paragraph via [PangoLayout].

    [PangoLayoutLine] structures are obtained by calling
    {{!Ocpango.Layout.class-type-layout_t.method-get_line}[Pango.Layout.get_line]}
    and are only valid until the text, attributes, or settings of the parent
    [PangoLayout] are modified.

    The same type and functions as {!Ocpango.Raw.Layout_line}. *)

include module type of struct
  include Raw.Layout_line
end
