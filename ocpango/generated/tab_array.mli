(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoTabArray] contains an array of tab stops.

    [PangoTabArray] can be used to set tab stops in a [PangoLayout]. Each tab
    stop has an alignment, a position, and optionally a character to use as
    decimal point.

    The same type and functions as {!Ocpango.Raw.Tab_array}. *)

include module type of struct
  include Raw.Tab_array
end
