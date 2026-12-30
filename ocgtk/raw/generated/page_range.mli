(* GENERATED CODE - DO NOT EDIT *)
(* PageRange: PageRange *)

(** A range of pages to print.

    See also
    {{!Ocgtk.Raw.Print_settings.val-set_page_ranges}[Gtk.PrintSettings.set_page_ranges]}.

    Layer 2 code can use {!Ocgtk.Page_range}, with the same [t]. *)

type t = {
  start : int;  (** start of page range. *)
  end_ : int;  (** end of page range. *)
}

val make : start:int -> end_:int -> t
(** A record with these fields. *)

(* Methods *)
