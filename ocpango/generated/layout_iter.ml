(* GENERATED CODE - DO NOT EDIT *)

include Raw.Layout_iter

let get_layout self =
  Option.map (new Layout.layout) (Raw.Layout_iter.get_layout self)
