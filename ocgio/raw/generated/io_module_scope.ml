(* GENERATED CODE - DO NOT EDIT *)
(* IOModuleScope: IOModuleScope *)

(** Represents a scope for loading IO modules. A scope can be used for blocking
    duplicate modules, or blocking a module you don't want to load.

    The scope can be used with
    [g_io_modules_load_all_in_directory_with_scope ()] or
    [g_io_modules_scan_all_in_directory_with_scope ()].

    Layer 2 code can use {!Ocgio.Io_module_scope}, with the same [t]. *)

type t = [ `gio_io_module_scope ] Gobject.record

(* Methods *)

external block : t -> string -> unit = "ml_g_io_module_scope_block"
(** Block modules with the given [basename] from being loaded when this scope is
    used with [g_io_modules_scan_all_in_directory_with_scope ()] or
    [g_io_modules_load_all_in_directory_with_scope ()]. *)
