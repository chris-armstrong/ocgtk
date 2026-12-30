(* GENERATED CODE - DO NOT EDIT *)

include Raw.Accessible_list

let new_from_array (accessibles : Accessible.accessible_t array) n_accessibles =
  Raw.Accessible_list.new_from_array
    (Array.map (fun c -> c#as_accessible) accessibles)
    n_accessibles

let new_from_list (list : Accessible.accessible_t list) =
  Raw.Accessible_list.new_from_list (List.map (fun c -> c#as_accessible) list)

let get_objects self =
  List.map
    (fun ret -> new Accessible.accessible ret)
    (Raw.Accessible_list.get_objects self)
