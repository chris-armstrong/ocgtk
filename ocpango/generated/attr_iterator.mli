(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoAttrIterator] is used to iterate through a [PangoAttrList].

    A new iterator is created with
    {{!Ocpango.Attr_list.val-get_iterator}[Pango.AttrList.get_iterator]}. Once
    the iterator is created, it can be advanced through the style changes in the
    text using {{!Ocpango.Attr_iterator.val-next}[Pango.AttrIterator.next]}. At
    each style change, the range of the current style segment and the attributes
    currently in effect can be queried.

    The same type and functions as {!Ocpango.Raw.Attr_iterator}. *)

include module type of struct
  include Raw.Attr_iterator
end
