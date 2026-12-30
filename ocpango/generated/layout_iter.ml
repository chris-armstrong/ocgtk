(* GENERATED CODE - DO NOT EDIT *)

include Raw.Layout_iter

let get_layout self =
  Option.map
    (fun ret -> new Layout.layout ret)
    (Raw.Layout_iter.get_layout self)
