(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoFontDescription] describes a font in an implementation-independent
    manner.

    [PangoFontDescription] structures are used both to list what fonts are
    available on the system and also for specifying the characteristics of a
    font to load.

    The same type and functions as {!Ocpango.Raw.Font_description}. *)

include module type of struct
  include Raw.Font_description
end
