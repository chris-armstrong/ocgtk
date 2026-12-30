(* GENERATED CODE - DO NOT EDIT *)
(* KeymapKey: KeymapKey *)

(** Represents a hardware key that can be mapped to a keyval.

    Layer 2 code can use {!Ocgdk.Keymap_key}, with the same [t]. *)

type t = {
  keycode : int;
      (** the hardware keycode. This is an identifying number for a physical
          key. *)
  group : int;
      (** indicates movement in a horizontal direction. Usually groups are used
          for two different languages. In group 0, a key might have two English
          characters, and in group 1 it might have two Hebrew characters. The
          Hebrew characters will be printed on the key next to the English
          characters. *)
  level : int;
      [@ocaml.doc
        "indicates which symbol on the key will be used, in a vertical \
         direction.\n\
         So on a standard US keyboard, the key with the number “1” on it also \
         has the\n\
         exclamation point (\"!\") character on it. The level indicates \
         whether to use\n\
         the “1” or the “!” symbol. The letter keys are considered to have a \
         lowercase\n\
         letter at level 0, and an uppercase letter at level 1, though only the\n\
         uppercase letter is printed."]
}

val make : keycode:int -> group:int -> level:int -> t
(** A record with these fields. *)

(* Methods *)
