(* GENERATED CODE - DO NOT EDIT *)

include Raw.Accessible_list

let new_from_list (list : Accessible.accessible_t list) =
  Raw.Accessible_list.new_from_list (List.map (fun c -> c#as_accessible) list)

let get_objects self =
  List.map
    (fun ret -> new Accessible.accessible ret)
    (Raw.Accessible_list.get_objects self)
