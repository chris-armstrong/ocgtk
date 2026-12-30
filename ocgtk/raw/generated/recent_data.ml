(* GENERATED CODE - DO NOT EDIT *)
(* RecentData: RecentData *)

(** Meta-data to be passed to
    {{!Ocgtk.Raw.Recent_manager.val-add_full}[gtk_recent_manager_add_full ()]}
    when registering a recently used resource.

    Layer 2 code can use {!Ocgtk.Recent_data}, with the same [t]. *)

type t = {
  display_name : string option;
  description : string option;
  mime_type : string;
  app_name : string;
  app_exec : string;
  groups : string array;
  is_private : bool;
}

let make ?display_name ?description ~mime_type ~app_name ~app_exec
    ?(groups = [||]) ?(is_private = false) () =
  {
    display_name;
    description;
    mime_type;
    app_name;
    app_exec;
    groups;
    is_private;
  }

(* Methods *)
