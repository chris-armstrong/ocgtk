(* GENERATED CODE - DO NOT EDIT *)

include Raw.Tree_row_reference

let new_ (model : Tree_model.tree_model_t) path =
  Raw.Tree_row_reference.new_ model#as_tree_model path

let new_proxy proxy (model : Tree_model.tree_model_t) path =
  Raw.Tree_row_reference.new_proxy proxy model#as_tree_model path

let get_model self =
  new Tree_model.tree_model (Raw.Tree_row_reference.get_model self)
