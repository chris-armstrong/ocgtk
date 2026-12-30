(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoAttrList] represents a list of attributes that apply to a section of
    text.

    The attributes in a [PangoAttrList] are, in general, allowed to overlap in
    an arbitrary fashion. However, if the attributes are manipulated only
    through {{!Ocpango.Attr_list.val-change}[Pango.AttrList.change]}, the
    overlap between properties will meet stricter criteria.

    Since the [PangoAttrList] structure is stored as a linear list, it is not
    suitable for storing attributes for large amounts of text. In general, you
    should not use a single [PangoAttrList] for more than one paragraph of text.

    The same type and functions as {!Ocpango.Raw.Attr_list}. *)

include module type of struct
  include Raw.Attr_list
end
