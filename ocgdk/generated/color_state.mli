(* GENERATED CODE - DO NOT EDIT *)

(** Provides information to interpret colors and pixels in a variety of ways.

    They are also known as
    {{:https://en.wikipedia.org/wiki/Color_space}{i color spaces}}.

    Crucially, GTK knows how to convert colors from one color state to another.

    [GdkColorState] objects are immutable and therefore threadsafe.

    The same type and functions as {!Ocgdk.Raw.Color_state}, except that objects
    are passed and returned as layer 2 objects. *)

type t = Raw.Color_state.t

external gtype : unit -> Gobject.Type.t = "ml_gdk_color_state_get_type"

external ref : t -> t = "ml_gdk_color_state_ref"
(** Increase the reference count of [self]. *)

external equivalent : t -> t -> bool = "ml_gdk_color_state_equivalent"
(** Compares two [GdkColorStates] for equivalence.

    Two objects that represent the same color state should be equivalent, even
    though they may not be equal in the sense of
    {{!Ocgdk.Color_state.val-equal}[Gdk.ColorState.equal]}. *)

external equal : t -> t -> bool = "ml_gdk_color_state_equal"
(** Compares two [GdkColorStates] for equality.

    Note that this function is not guaranteed to be perfect and two objects
    describing the same color state may compare not equal. However, different
    color states will never compare equal. *)

val create_cicp_params : t -> Cicp_params.cicp_params_t option
(** Create a {{!Ocgdk.Cicp_params.class-type-cicp_params_t}[Gdk.CicpParams]}
    representing the colorstate.

    It is not guaranteed that every [GdkColorState] can be represented with Cicp
    parameters. If that is the case, this function returns [None]. *)
