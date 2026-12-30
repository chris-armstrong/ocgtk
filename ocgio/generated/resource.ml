(* GENERATED CODE - DO NOT EDIT *)

include Raw.Resource

let open_stream self path lookup_flags =
  Result.map
    (fun ret -> new Input_stream.input_stream ret)
    (Raw.Resource.open_stream self path lookup_flags)
