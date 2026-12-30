(* GENERATED CODE - DO NOT EDIT *)
(* Color: Color *)

(** The [PangoColor] structure is used to represent a color in an uncalibrated
    RGB color-space.

    Layer 2 code can use {!Ocpango.Color}, with the same [t]. *)

type t = {
  red : UInt16.t;  (** value of red component *)
  green : UInt16.t;  (** value of green component *)
  blue : UInt16.t;  (** value of blue component *)
}

val make : red:UInt16.t -> green:UInt16.t -> blue:UInt16.t -> t
(** A record with these fields. *)

external of_value : Gobject.Value.t -> t = "ml_pango_color_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_pango_color_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_pango_color_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_pango_color_get_type"

(* Methods *)

external to_string : t -> string = "ml_pango_color_to_string"
(** Returns a textual specification of [color].

    The string is in the hexadecimal form [#rrrrggggbbbb], where [r], [g] and
    [b] are hex digits representing the red, green, and blue components
    respectively. *)

external parse_with_alpha : string -> (t * UInt16.t) option
  = "ml_pango_color_parse_with_alpha"
(** Fill in the fields of a color from a string specification.

    The string can either one of a large set of standard names. (Taken from the
    CSS Color {{:https://www.w3.org/TR/css-color-4/#named-colors}specification},
    or it can be a hexadecimal value in the form [#rgb], [#rrggbb], [#rrrgggbbb]
    or [#rrrrggggbbbb] where [r], [g] and [b] are hex digits of the red, green,
    and blue components of the color, respectively. (White in the four forms is
    [#fff], [#ffffff], [#fffffffff] and [#ffffffffffff].)

    Additionally, parse strings of the form [#rgba], [#rrggbbaa],
    [#rrrrggggbbbbaaaa], if [alpha] is not [None], and set [alpha] to the value
    specified by the hex digits for [a]. If no alpha component is found in
    [spec], [alpha] is set to 0xffff (for a solid color). *)

external parse : string -> t option = "ml_pango_color_parse"
(** Fill in the fields of a color from a string specification.

    The string can either one of a large set of standard names. (Taken from the
    CSS Color {{:https://www.w3.org/TR/css-color-4/#named-colors}specification},
    or it can be a value in the form [#rgb], [#rrggbb], [#rrrgggbbb] or
    [#rrrrggggbbbb], where [r], [g] and [b] are hex digits of the red, green,
    and blue components of the color, respectively. (White in the four forms is
    [#fff], [#ffffff], [#fffffffff] and [#ffffffffffff].) *)
