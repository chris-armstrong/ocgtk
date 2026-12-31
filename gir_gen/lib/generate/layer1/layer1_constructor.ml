(* Layer 1 Constructor - Constructor generation for OCaml interfaces *)

open StdLabels
open Types

(** Build constructor signature string from parameters *)
let build_constructor_signature ~ctx ~class_name ctor =
  let param_types =
    List.map
      ~f:(Layer1_helpers.map_constructor_param ~ctx ~class_name)
      (Length_parameter.filtered_constructor_parameters ctor)
  in
  let return_type = Layer1_helpers.result_type ~throws:ctor.throws "t" in
  (* Generate signature: param1 -> param2 -> ... -> t *)
  if List.length param_types = 0 then Fmt.str "unit -> %s" return_type
  else String.concat ~sep:" -> " (param_types @ [ return_type ])

(** Generate a single constructor declaration and write it to the buffer *)
let generate_constructor_decl ~ctx ~class_name ~buf (ctor : gir_constructor) =
  let doc =
    Entity_doc.constructor ~refs:(Doc_resolve.env_of_ctx ctx) ~class_name ctor
  in
  let param_count =
    max 1 (List.length (Length_parameter.filtered_constructor_parameters ctor))
  in
  Layer1_helpers.documented_external ~doc
    ~ocaml_name:(Utils.ocaml_constructor_name ~class_name ctor)
    ~signature:(build_constructor_signature ~ctx ~class_name ctor)
    ~ml_name:(Utils.ml_constructor_name ~class_name ~constructor:ctor)
    ~param_count
  |> Buffer.add_string buf
