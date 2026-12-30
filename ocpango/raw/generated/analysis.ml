(* GENERATED CODE - DO NOT EDIT *)
(* Analysis: Analysis *)

(** The [PangoAnalysis] structure stores information about the properties of a
    segment of text.

    Layer 2 code can use {!Ocpango.Analysis}, with the same [t]. *)

type t = {
  font : Context_and__font_and__font_map_and__fontset.Font.t option;
  level : UInt8.t;
  gravity : UInt8.t;
  flags : UInt8.t;
  script : UInt8.t;
  language : Language.t option;
}

let make ?font ~level ~gravity ?(flags = UInt8.of_int 0)
    ?(script = UInt8.of_int 0) ?language () =
  { font; level; gravity; flags; script; language }

(* Methods *)
