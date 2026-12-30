(* GENERATED CODE - DO NOT EDIT *)
(* TimeCoord: TimeCoord *)

(** Stores a single event in a motion history.

    To check whether an axis is present, check whether the corresponding flag
    from the {{!Ocgdk.Enums.type-axisflags}[Gdk.AxisFlags]} enumeration is set
    in the [flags] To access individual axis values, use the values of the
    values of the {{!Ocgdk.Enums.type-axisuse}[Gdk.AxisUse]} enumerations as
    indices.

    Layer 2 code can use {!Ocgdk.Time_coord}, with the same [t]. *)

type t = { time : UInt32.t; flags : Ocgdk_enums.axisflags; axes : float array }

let make ~time ~flags ~axes = { time; flags; axes }

(* Methods *)
