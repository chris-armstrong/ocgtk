(* GENERATED CODE - DO NOT EDIT *)

(** An auxiliary object for printing that allows decoupling the setup from the
    printing.

    A print setup is obtained by calling [Gtk.PrintDialog.setup], and can later
    be passed to print functions such as [Gtk.PrintDialog.print].

    Print setups can be reused for multiple print calls.

    Applications may wish to store the page_setup and print_settings from the
    print setup and copy them to the PrintDialog if they want to keep using
    them.

    The same type and functions as {!Ocgtk.Raw.Print_setup}, except that objects
    are passed and returned as layer 2 objects. *)

type t = Raw.Print_setup.t

external gtype : unit -> Gobject.Type.t = "ml_gtk_print_setup_get_type"

external ref : t -> t = "ml_gtk_print_setup_ref"
(** Increase the reference count of [setup]. *)

val get_print_settings : t -> Print_settings.print_settings_t
(** Returns the print settings of [setup].

    They may be different from the [GtkPrintDialog]'s settings if the user
    changed them during the setup process. *)

val get_page_setup : t -> Page_setup.page_setup_t
(** Returns the page setup of [setup].

    It may be different from the [GtkPrintDialog]'s page setup if the user
    changed it during the setup process. *)
