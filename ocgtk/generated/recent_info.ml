(* GENERATED CODE - DO NOT EDIT *)

include Raw.Recent_info

let get_gicon self =
  Option.map
    (fun ret -> new Ocgio.Icon.icon ret)
    (Raw.Recent_info.get_gicon self)

let create_app_info self app_name =
  Result.map
    (Option.map (fun ret -> new Ocgio.App_info.app_info ret))
    (Raw.Recent_info.create_app_info self app_name)
