(* GENERATED CODE - DO NOT EDIT *)
(* Shadow: Shadow *)

(** The shadow parameters in a shadow node.

    Layer 2 code can use {!Ocgsk.Shadow}, with the same [t]. *)

type t = {
  color : Ocgdk_raw.Rgb_a.t;  (** the color of the shadow *)
  dx : float;  (** the horizontal offset of the shadow *)
  dy : float;  (** the vertical offset of the shadow *)
  radius : float;  (** the radius of the shadow *)
}

val make : color:Ocgdk_raw.Rgb_a.t -> dx:float -> dy:float -> radius:float -> t
(** A record with these fields. *)

(* Methods *)
