(* GENERATED CODE - DO NOT EDIT *)
(* ColorStop: ColorStop *)

(** A color stop in a gradient node.

    Layer 2 code can use {!Ocgsk.Color_stop}, with the same [t]. *)

type t = {
  offset : float;  (** the offset of the color stop *)
  color : Ocgdk_raw.Rgb_a.t;  (** the color at the given offset *)
}

val make : offset:float -> color:Ocgdk_raw.Rgb_a.t -> t
(** A record with these fields. *)

(* Methods *)
