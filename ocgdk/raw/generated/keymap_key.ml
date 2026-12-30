(* GENERATED CODE - DO NOT EDIT *)
(* KeymapKey: KeymapKey *)

(** Represents a hardware key that can be mapped to a keyval.

    Layer 2 code can use {!Ocgdk.Keymap_key}, with the same [t]. *)

type t = { keycode : int; group : int; level : int }

let make ~keycode ~group ~level = { keycode; group; level }

(* Methods *)
