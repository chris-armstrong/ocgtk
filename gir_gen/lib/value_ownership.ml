open Types

let is_owned = function
  | TransferFull | TransferContainer | TransferFloating -> true
  | TransferNone -> false

let are_elements_owned = function
  | TransferFull | TransferFloating -> true
  | TransferNone | TransferContainer -> false

let is_consumed = function
  | TransferFull -> true
  | TransferNone | TransferContainer | TransferFloating -> false

let c_to_ml_converter ~owned (mapping : type_mapping) =
  match mapping.transfer_strategy with
  | Ts_value _ | Ts_value_pointers | Ts_boxed _ | Ts_plain_data
  | Ts_plain_pointers | Ts_c_owned ->
      if owned then Record_ownership.adopt_to_ml mapping.c_type
      else
        Record_ownership.borrowed_to_ml ~c_type:mapping.c_type
          mapping.transfer_strategy
  | Ts_string when owned -> "copy_string_g_free"
  | Ts_gerror when owned -> Record_ownership.adopt_to_ml "GError"
  | Ts_none | Ts_string | Ts_gobject | Ts_gvariant | Ts_gbytes | Ts_gerror ->
      mapping.c_to_ml

let element_to_ml ~owned (mapping : type_mapping) expr =
  let converter = c_to_ml_converter ~owned mapping in
  match mapping.transfer_strategy with
  (* The code that frees the array frees its strings too. *)
  | Ts_string -> Fmt.str "%s(%s)" mapping.c_to_ml expr
  | Ts_gobject when not owned -> Fmt.str "%s(ml_object_ref(%s))" converter expr
  | Ts_gvariant when not owned -> Fmt.str "%s(g_variant_ref(%s))" converter expr
  | Ts_gbytes when not owned -> Fmt.str "%s(g_bytes_ref(%s))" converter expr
  | Ts_gobject | Ts_gvariant | Ts_gbytes | Ts_gerror | Ts_value _
  | Ts_value_pointers | Ts_boxed _ | Ts_plain_data | Ts_plain_pointers
  | Ts_c_owned | Ts_none ->
      Fmt.str "%s(%s)" converter expr

let ref_from_ml = "ml_object_ref_of_val"

let ml_to_c_converter ~consumed (mapping : type_mapping) =
  match mapping.transfer_strategy with
  | (Ts_value _ | Ts_boxed _ | Ts_plain_data) when consumed ->
      Record_ownership.copy_from_ml mapping.c_type
  | Ts_string when consumed -> "String_copy"
  | Ts_gobject when consumed -> ref_from_ml
  | Ts_gbytes when consumed -> "GBytes_ref_of_val"
  | Ts_gerror when consumed -> Record_ownership.copy_from_ml "GError"
  | Ts_value _ | Ts_boxed _ | Ts_plain_data | Ts_gobject | Ts_value_pointers
  | Ts_plain_pointers | Ts_c_owned | Ts_none | Ts_string | Ts_gvariant
  | Ts_gbytes | Ts_gerror ->
      mapping.ml_to_c

let ref_statement ~var ~transfer (mapping : type_mapping) =
  let call name = Fmt.str "\nif (%s) %s(%s);" var name var in
  match (mapping.transfer_strategy, transfer) with
  | Ts_gobject, (TransferNone | TransferFloating) -> call "ml_object_ref_sink"
  | Ts_gvariant, TransferNone -> call "g_variant_ref"
  | Ts_gbytes, TransferNone -> call "g_bytes_ref"
  | Ts_gobject, (TransferFull | TransferContainer)
  | ( (Ts_gvariant | Ts_gbytes),
      (TransferFull | TransferContainer | TransferFloating) )
  | ( ( Ts_none | Ts_string | Ts_value _ | Ts_value_pointers | Ts_boxed _
      | Ts_plain_data | Ts_plain_pointers | Ts_c_owned | Ts_gerror ),
      _ ) ->
      ""
