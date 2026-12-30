(* GENERATED CODE - DO NOT EDIT *)
(* ColorStop: ColorStop *)

(** A color stop in a gradient node.

    Layer 2 code can use {!Ocgsk.Color_stop}, with the same [t]. *)

type t = { offset : float; color : Ocgdk_raw.Rgb_a.t }

let make ~offset ~color = { offset; color }

(* Methods *)
