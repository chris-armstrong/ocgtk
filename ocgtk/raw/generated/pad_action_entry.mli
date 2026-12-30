(* GENERATED CODE - DO NOT EDIT *)
(* PadActionEntry: PadActionEntry *)

(** Struct defining a pad action entry.

    Layer 2 code can use {!Ocgtk.Pad_action_entry}, with the same [t]. *)

type t = {
  type_ : Ocgtk_enums.padactiontype;
      (** the type of pad feature that will trigger this action entry. *)
  index : int;
      (** the 0-indexed button/ring/strip/dial number that will trigger this
          action entry. *)
  mode : int;
      (** the mode that will trigger this action entry, or -1 for all modes. *)
  label : string;
      (** Human readable description of this action entry, this string should be
          deemed user-visible. *)
  action_name : string;
      (** action name that will be activated in the [GActionGroup]. *)
}

val make :
  type_:Ocgtk_enums.padactiontype ->
  index:int ->
  mode:int ->
  label:string ->
  action_name:string ->
  t
(** A record with these fields. *)

(* Methods *)
