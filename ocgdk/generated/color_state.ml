(* GENERATED CODE - DO NOT EDIT *)

include Raw.Color_state

let create_cicp_params self =
  Option.map
    (new Cicp_params.cicp_params)
    (Raw.Color_state.create_cicp_params self)
