(* GENERATED CODE - DO NOT EDIT *)
(* RGBA: RGBA *)

(** Represents a color, in a way that is compatible with cairo’s notion of
    color.

    [GdkRGBA] is a convenient way to pass colors around. It’s based on cairo’s
    way to deal with colors and mirrors its behavior. All values are in the
    range from 0.0 to 1.0 inclusive. So the color (0.0, 0.0, 0.0, 0.0)
    represents transparent black and (1.0, 1.0, 1.0, 1.0) is opaque white. Other
    values will be clamped to this range when drawing.

    Layer 2 code can use {!Ocgdk.Rgb_a}, with the same [t]. *)

type t = {
  red : float;
      (** The intensity of the red channel from 0.0 to 1.0 inclusive *)
  green : float;
      (** The intensity of the green channel from 0.0 to 1.0 inclusive *)
  blue : float;
      (** The intensity of the blue channel from 0.0 to 1.0 inclusive *)
  alpha : float;
      (** The opacity of the color from 0.0 for completely translucent to 1.0
          for opaque *)
}

val make : red:float -> green:float -> blue:float -> alpha:float -> t
(** A record with these fields. *)

external of_value : Gobject.Value.t -> t = "ml_gdk_rgb_a_of_value"
(** The record in a [GValue].

    @raise Invalid_argument if the value holds another type.
    @raise Failure if it holds no record. *)

external to_value : t -> Gobject.Value.t = "ml_gdk_rgb_a_to_value"
(** A new [GValue] holding the record. *)

external set_closure_arg : Gobject.Closure.argv -> pos:int -> t -> unit
  = "ml_gdk_rgb_a_set_closure_arg"
(** Overwrites the record that a signal passes for its handler to fill in.
    Generated handlers use this.

    @raise Failure once the handler has returned. *)

external gtype : unit -> Gobject.Type.t = "ml_gdk_rgb_a_get_type"

(* Methods *)

external to_string : t -> string = "ml_gdk_rgba_to_string"
(** Returns a textual specification of [rgba] in the form [rgb(r,g,b)] or
    [rgba(r,g,b,a)], where “r”, “g”, “b” and “a” represent the red, green, blue
    and alpha values respectively. “r”, “g”, and “b” are represented as integers
    in the range 0 to 255, and “a” is represented as a floating point value in
    the range 0 to 1.

    These string forms are string forms that are supported by the CSS3 colors
    module, and can be parsed by {{!Ocgdk.Raw.Rgb_a.val-parse}[Gdk.RGBA.parse]}.

    Note that this string representation may lose some precision, since “r”, “g”
    and “b” are represented as 8-bit integers. If this is a concern, you should
    use a different representation. *)

external parse : string -> t option = "ml_gdk_rgba_parse"
[@@ocaml.doc
  "Parses a textual representation of a color.\n\n\
   The string can be either one of:\n\n\
   - A standard name (Taken from the CSS specification).\n\
   - A hexadecimal value in the form “#rgb”, “#rrggbb”,\n\
   “#rrrgggbbb” or ”#rrrrggggbbbb”\n\
   - A hexadecimal value in the form “#rgba”, “#rrggbbaa”,\n\
   or ”#rrrrggggbbbbaaaa”\n\
   - A RGB color in the form “rgb(r,g,b)” (In this case the color\n\
   will have full opacity)\n\
   - A RGBA color in the form “rgba(r,g,b,a)”\n\
   - A HSL color in the form \"hsl(hue, saturation, lightness)\"\n\
   - A HSLA color in the form \"hsla(hue, saturation, lightness, alpha)\"\n\n\
   Where “r”, “g”, “b” and “a” are respectively the red, green,\n\
   blue and alpha color values. In the last two cases, “r”, “g”,\n\
   and “b” are either integers in the range 0 to 255 or percentage\n\
   values in the range 0% to 100%, and a is a floating point value\n\
   in the range 0 to 1."]

external is_opaque : t -> bool = "ml_gdk_rgba_is_opaque"
(** Checks if an [rgba] value is opaque.

    That is, drawing with the value will not retain any results from previous
    contents. *)

external is_clear : t -> bool = "ml_gdk_rgba_is_clear"
(** Checks if an [rgba] value is transparent.

    That is, drawing with the value would not produce any change. *)

external hash : t -> int = "ml_gdk_rgba_hash"
(** A hash function suitable for using for a hash table that stores [GdkRGBA]s.
*)

external equal : t -> t -> bool = "ml_gdk_rgba_equal"
(** Compares two [GdkRGBA] colors. *)
