(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoFontMetrics] structure holds the overall metric information for a
    font.

    The information in a [PangoFontMetrics] structure may be restricted to a
    script. The fields of this structure are private to implementations of a
    font backend. See the documentation of the corresponding getters for
    documentation of their meaning.

    For an overview of the most important metrics, see:

    Font metrics

    The same type and functions as {!Ocpango.Raw.Font_metrics}. *)

include module type of struct
  include Raw.Font_metrics
end
