(* GENERATED CODE - DO NOT EDIT *)

(** Defines a part of a CSS document.

    Because sections are nested into one another, you can use
    {{!Ocgtk.Css_section.val-get_parent}[CssSection.get_parent]} to get the
    containing region.

    The same type and functions as {!Ocgtk.Raw.Css_section}, except that objects
    are passed and returned as layer 2 objects. *)

type t = Raw.Css_section.t

external gtype : unit -> Gobject.Type.t = "ml_gtk_css_section_get_type"

val new_ :
  Ocgio.File.file_t option -> Raw.Css_location.t -> Raw.Css_location.t -> t
(** Creates a new [GtkCssSection] referring to the section in the given [file]
    from the [start] location to the [end] location. *)

val new_with_bytes :
  Ocgio.File.file_t option ->
  Glib_bytes.t option ->
  Raw.Css_location.t ->
  Raw.Css_location.t ->
  t
(** Creates a new [GtkCssSection] referring to the section in the given [file]
    or the given [bytes] from the [start] location to the [end] location. *)

external to_string : t -> string = "ml_gtk_css_section_to_string"
(** Prints the section into a human-readable text form using
    [Gtk.CssSection.print]. *)

external ref : t -> t = "ml_gtk_css_section_ref"
(** Increments the reference count on [section]. *)

external get_start_location : t -> Raw.Css_location.t
  = "ml_gtk_css_section_get_start_location"
(** Returns the location in the CSS document where this section starts. *)

external get_parent : t -> t option = "ml_gtk_css_section_get_parent"
(** Gets the parent section for the given [section].

    The parent section is the section that contains this [section]. A special
    case are sections of type [GTK_CSS_SECTION_DOCUMENT]. Their parent will
    either be [None] if they are the original CSS document that was loaded by
    {{!Ocgtk.Css_provider.class-type-css_provider_t.method-load_from_file}[Gtk.CssProvider.load_from_file]}
    or a section of type [GTK_CSS_SECTION_IMPORT] if it was loaded with an
    [@import] rule from a different file. *)

val get_file : t -> Ocgio.File.file_t option
(** Gets the file that [section] was parsed from.

    If no such file exists, for example because the CSS was loaded via
    {{!Ocgtk.Css_provider.class-type-css_provider_t.method-load_from_data}[Gtk.CssProvider.load_from_data]},
    then [None] is returned. *)

external get_end_location : t -> Raw.Css_location.t
  = "ml_gtk_css_section_get_end_location"
(** Returns the location in the CSS document where this section ends. *)

external get_bytes : t -> Glib_bytes.t option = "ml_gtk_css_section_get_bytes"
(** Gets the bytes that [section] was parsed from. *)
