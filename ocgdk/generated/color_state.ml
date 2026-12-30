(* GENERATED CODE - DO NOT EDIT *)

include Raw.Color_state

let create_cicp_params self =
  Option.map
    (fun ret -> new Cicp_params.cicp_params ret)
    (Raw.Color_state.create_cicp_params self)
