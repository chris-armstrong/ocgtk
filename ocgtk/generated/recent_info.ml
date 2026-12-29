(* GENERATED CODE - DO NOT EDIT *)

include Raw.Recent_info

let get_gicon self =
  Option.map (new Ocgio.Icon.icon) (Raw.Recent_info.get_gicon self)

let create_app_info self app_name =
  Result.map
    (Option.map (new Ocgio.App_info.app_info))
    (Raw.Recent_info.create_app_info self app_name)
