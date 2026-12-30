(* GENERATED CODE - DO NOT EDIT *)
(* ColorState, a member of the cyclic module Cicp_params_and__color_state *)

(** Provides information to interpret colors and pixels in a variety of ways.

    They are also known as
    {{:https://en.wikipedia.org/wiki/Color_space}{i color spaces}}.

    Crucially, GTK knows how to convert colors from one color state to another.

    [GdkColorState] objects are immutable and therefore threadsafe.

    Layer 2 code can use {!Ocgdk.Color_state}, with the same [t]. *)

include module type of struct
  include Cicp_params_and__color_state.Color_state
end
