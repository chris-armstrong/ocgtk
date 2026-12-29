(* GENERATED CODE - DO NOT EDIT *)

include Raw.Print_setup

let get_print_settings self =
  new Print_settings.print_settings (Raw.Print_setup.get_print_settings self)

let get_page_setup self =
  new Page_setup.page_setup (Raw.Print_setup.get_page_setup self)
