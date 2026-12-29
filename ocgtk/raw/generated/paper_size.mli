(* GENERATED CODE - DO NOT EDIT *)
(* PaperSize: PaperSize *)

(** [GtkPaperSize] handles paper sizes.

    It uses the standard called PWG 5101.1-2002 PWG: Standard for Media
    Standardized Names to name the paper sizes (and to get the data for the page
    sizes). In addition to standard paper sizes, [GtkPaperSize] allows to
    construct custom paper sizes with arbitrary dimensions.

    The [GtkPaperSize] object stores not only the dimensions (width and height)
    of a paper size and its name, it also provides default print margins.

    Layer 2 code can use {!Ocgtk.Paper_size}, with the same [t]. *)

type t = [ `gtk_paper_size ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gtk_paper_size_get_type"

external new_ : string option -> t = "ml_gtk_paper_size_new"
(** Creates a new [GtkPaperSize] object by parsing a PWG 5101.1-2002 paper name.

    If [name] is [None], the default paper size is returned, see
    [Gtk.PaperSize.get_default]. *)

external new_custom :
  string -> string -> float -> float -> Ocgtk_enums.unit -> t
  = "ml_gtk_paper_size_new_custom"
(** Creates a new [GtkPaperSize] object with the given parameters. *)

external new_from_gvariant : Gvariant.t -> t
  = "ml_gtk_paper_size_new_from_gvariant"
(** Deserialize a paper size from a [GVariant].

    The `GVariant must be in the format produced by
    {{!Ocgtk.Raw.Paper_size.val-to_gvariant}[Gtk.PaperSize.to_gvariant]}. *)

external new_from_ipp : string -> float -> float -> t
  = "ml_gtk_paper_size_new_from_ipp"
(** Creates a new [GtkPaperSize] object by using IPP information.

    If [ipp_name] is not a recognized paper name, [width] and [height] are used
    to construct a custom [GtkPaperSize] object. *)

external new_from_ppd : string -> string -> float -> float -> t
  = "ml_gtk_paper_size_new_from_ppd"
(** Creates a new [GtkPaperSize] object by using PPD information.

    If [ppd_name] is not a recognized PPD paper name, [ppd_display_name],
    [width] and [height] are used to construct a custom [GtkPaperSize] object.
*)

(* Methods *)

external to_gvariant : t -> Gvariant.t = "ml_gtk_paper_size_to_gvariant"
(** Serialize a paper size to an [a{sv}] variant. *)

external set_size : t -> float -> float -> Ocgtk_enums.unit -> unit
  = "ml_gtk_paper_size_set_size"
(** Changes the dimensions of a [size] to [width] x [height]. *)

external is_ipp : t -> bool = "ml_gtk_paper_size_is_ipp"
(** Returns [true] if [size] is an IPP standard paper size. *)

external is_equal : t -> t -> bool = "ml_gtk_paper_size_is_equal"
(** Compares two [GtkPaperSize] objects. *)

external is_custom : t -> bool = "ml_gtk_paper_size_is_custom"
(** Returns [true] if [size] is not a standard paper size. *)

external get_width : t -> Ocgtk_enums.unit -> float
  = "ml_gtk_paper_size_get_width"
(** Gets the paper width of the [GtkPaperSize], in units of [unit]. *)

external get_ppd_name : t -> string = "ml_gtk_paper_size_get_ppd_name"
(** Gets the PPD name of the [GtkPaperSize], which may be [None]. *)

external get_name : t -> string = "ml_gtk_paper_size_get_name"
(** Gets the name of the [GtkPaperSize]. *)

external get_height : t -> Ocgtk_enums.unit -> float
  = "ml_gtk_paper_size_get_height"
(** Gets the paper height of the [GtkPaperSize], in units of [unit]. *)

external get_display_name : t -> string = "ml_gtk_paper_size_get_display_name"
(** Gets the human-readable name of the [GtkPaperSize]. *)

external get_default_top_margin : t -> Ocgtk_enums.unit -> float
  = "ml_gtk_paper_size_get_default_top_margin"
(** Gets the default top margin for the [GtkPaperSize]. *)

external get_default_right_margin : t -> Ocgtk_enums.unit -> float
  = "ml_gtk_paper_size_get_default_right_margin"
(** Gets the default right margin for the [GtkPaperSize]. *)

external get_default_left_margin : t -> Ocgtk_enums.unit -> float
  = "ml_gtk_paper_size_get_default_left_margin"
(** Gets the default left margin for the [GtkPaperSize]. *)

external get_default_bottom_margin : t -> Ocgtk_enums.unit -> float
  = "ml_gtk_paper_size_get_default_bottom_margin"
(** Gets the default bottom margin for the [GtkPaperSize]. *)
