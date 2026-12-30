(* GENERATED CODE - DO NOT EDIT *)
(* Shadow: Shadow *)

(** The shadow parameters in a shadow node.

    Layer 2 code can use {!Ocgsk.Shadow}, with the same [t]. *)

type t = { color : Ocgdk_raw.Rgb_a.t; dx : float; dy : float; radius : float }

let make ~color ~dx ~dy ~radius = { color; dx; dy; radius }

(* Methods *)
