(* GENERATED CODE - DO NOT EDIT *)
(* PadActionEntry: PadActionEntry *)

(** Struct defining a pad action entry.

    Layer 2 code can use {!Ocgtk.Pad_action_entry}, with the same [t]. *)

type t = {
  type_ : Ocgtk_enums.padactiontype;
  index : int;
  mode : int;
  label : string;
  action_name : string;
}

let make ~type_ ~index ~mode ~label ~action_name =
  { type_; index; mode; label; action_name }

(* Methods *)
