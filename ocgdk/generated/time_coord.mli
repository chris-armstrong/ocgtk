(* GENERATED CODE - DO NOT EDIT *)

(** Stores a single event in a motion history.

    To check whether an axis is present, check whether the corresponding flag
    from the {{!Ocgdk.Enums.type-axisflags}[Gdk.AxisFlags]} enumeration is set
    in the [flags] To access individual axis values, use the values of the
    values of the {{!Ocgdk.Enums.type-axisuse}[Gdk.AxisUse]} enumerations as
    indices.

    The same type and functions as {!Ocgdk.Raw.Time_coord}. *)

include module type of struct
  include Raw.Time_coord
end
