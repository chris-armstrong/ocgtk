open Types

let is_float (mapping : type_mapping) = String.equal mapping.ocaml_type "float"

let get ~is_float ~convert array =
  if is_float then Fmt.str "Double_array_field(%s, i)" array
  else convert (Fmt.str "Field(%s, i)" array)

let alloc ~is_float length =
  if is_float then Fmt.str "caml_alloc_float_array(%s)" length
  else Fmt.str "caml_alloc(%s, 0)" length

let store ~is_float array item =
  Fmt.str "%s(%s, i, %s);"
    (if is_float then "Store_double_array_field" else "Store_field")
    array item
