open StdLabels
open Types

let returns ~ctx (record : gir_record) (meth : gir_method) =
  let _, name = Utils.name_to_parts ~ctx meth.return_type.name in
  String.equal name record.record_name

let has_name ~prefix (meth : gir_method) =
  String.equal meth.method_name prefix
  || String.starts_with ~prefix:(prefix ^ "_") meth.method_name

(* An initialiser returns the record it was given. One that doesn't, such as
   [pango_attribute_init], may need memory that is already set up. *)
let is_initialiser ~ctx record meth =
  has_name ~prefix:"init" meth
  && returns ~ctx record meth
  && Record_ownership.is_plain_data ~ctx record

let is_parser meth =
  has_name ~prefix:"parse" meth && Gir_type_pred.is_boolean meth.return_type

let role ~ctx (record : gir_record) (meth : gir_method) =
  if meth.instance_is_const || meth.throws then Instance_in
  else if is_initialiser ~ctx record meth then Instance_filled
  else if not (Record_ownership.is_value_record ~ctx record) then Instance_in
  else if is_parser meth then Instance_filled
  else if returns ~ctx record meth then
    (* The result is already the changed record. *)
    Instance_in
  else Instance_updated

let is_filled (meth : gir_method) =
  match meth.instance_role with
  | Instance_filled -> true
  | Instance_in | Instance_updated -> false

let set_roles ~ctx (record : gir_record) =
  let methods =
    List.map record.methods ~f:(fun meth ->
        { meth with instance_role = role ~ctx record meth })
  in
  let is_hidden (ctor : gir_constructor) =
    String.equal ctor.ctor_name "alloc" && List.exists methods ~f:is_filled
  in
  let constructors =
    List.filter record.constructors ~f:(fun ctor -> not (is_hidden ctor))
  in
  { record with methods; constructors }

let is_optional meth =
  is_filled meth && Gir_type_pred.is_boolean meth.return_type

let c_param_names (meth : gir_method) =
  let args =
    List.filter (Length_parameter.filtered_method_parameters meth)
      ~f:(fun (p : gir_param) -> Gir_type_pred.Gir_direction.is_in p.direction)
    |> List.mapi ~f:(fun i _ -> Fmt.str "arg%d" (i + 1))
  in
  match args with
  | [] when is_filled meth -> [ "unit" ]
  | _ -> if is_filled meth then args else "self" :: args
