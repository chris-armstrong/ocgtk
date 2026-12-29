(* GENERATED CODE - DO NOT EDIT *)

(** Represents a scope for loading IO modules. A scope can be used for blocking
    duplicate modules, or blocking a module you don't want to load.

    The scope can be used with
    [g_io_modules_load_all_in_directory_with_scope ()] or
    [g_io_modules_scan_all_in_directory_with_scope ()].

    The same type and functions as {!Ocgio.Raw.Io_module_scope}. *)

include module type of struct
  include Raw.Io_module_scope
end
