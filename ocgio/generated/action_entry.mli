(* GENERATED CODE - DO NOT EDIT *)

(** This struct defines a single action. It is for use with
    [Gio.ActionMap.add_action_entries].

    The order of the items in the structure are intended to reflect frequency of
    use. It is permissible to use an incomplete initialiser in order to leave
    some of the later values as [None]. All values after [name] are optional.
    Additional optional fields may be added in the future.

    See [Gio.ActionMap.add_action_entries] for an example.

    The same type and functions as {!Ocgio.Raw.Action_entry}. *)

include module type of struct
  include Raw.Action_entry
end
