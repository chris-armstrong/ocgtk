class type attribute_t = object
  (** {2:methods Methods} *)

  method equal : Raw.Attribute.t -> bool
  (** Compare two attributes for equality.

      This compares only the actual value of the two attributes and not the
      ranges that the attributes apply to. *)

  method init : Raw.Attr_class.t -> unit
  (** Initializes [attr]'s klass to [klass], it's start_index to
      [PANGO_ATTR_INDEX_FROM_TEXT_BEGINNING] and end_index to
      [PANGO_ATTR_INDEX_TO_TEXT_END] such that the attribute applies to the
      entire text by default. *)

  (** {2:conversions Conversions} *)

  method as_attribute : Raw.Attribute.t
end

(* High-level class for Attribute *)
class attribute (obj : Raw.Attribute.t) : attribute_t =
  object (self)
    method equal : Raw.Attribute.t -> bool =
      fun attr2 -> Raw.Attribute.equal obj attr2

    method init : Raw.Attr_class.t -> unit =
      fun klass -> Raw.Attribute.init obj klass

    method as_attribute = obj
  end
