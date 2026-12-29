(* GENERATED CODE - DO NOT EDIT *)

(** Specifies a transfer function for a color component to be applied while
    rendering.

    The available functions include linear, piecewise-linear, gamma and step
    functions.

    Note that the transfer function is applied to un-premultiplied values, and
    all results are clamped to the \[0, 1\] range.

    The same type and functions as {!Ocgsk.Raw.Component_transfer}. *)

include module type of struct
  include Raw.Component_transfer
end
