open StdLabels
open Types

let ( let* ) = Option.bind

let is_boxed ~ctx (gir_type : gir_type) =
  match Type_mappings.find_type_mapping_for_gir_type ~ctx gir_type with
  | Some { transfer_strategy = Ts_boxed _; _ } -> true
  | Some
      {
        transfer_strategy =
          ( Ts_value _ | Ts_value_pointers | Ts_plain_data | Ts_plain_pointers
          | Ts_c_owned | Ts_none | Ts_string | Ts_gobject | Ts_gvariant
          | Ts_gbytes | Ts_gerror );
        _;
      }
  | None ->
      false

let holds_boxed ~ctx (gir_type : gir_type) =
  match gir_type.array with
  | Some { element_type; _ } ->
      Gir_type_pred.is_list gir_type && is_boxed ~ctx element_type
  | None -> is_boxed ~ctx gir_type

let is_borrowed_string ~name (p : gir_param) =
  String.equal p.param_name name
  && Option.is_none p.param_type.array
  && Gir_type_pred.is_string p.param_type
  && (not (Gir_type_pred.is_nullable_param p))
  &&
  match (p.direction, p.param_type.transfer_ownership) with
  | In, TransferNone -> true
  | In, (TransferFull | TransferContainer | TransferFloating) | (Out | InOut), _
    ->
      false

let parameter_error ~copied ~name parameters =
  if not (List.exists parameters ~f:(is_borrowed_string ~name)) then
    Some (Fmt.str "%s is not a string parameter that is always given" name)
  else if not copied then
    Some (Fmt.str "the collector can move %s, so it needs copy" name)
  else None

type instance = Object | Boxed_record | Other_record

let instance_error ~instance ~copied (meth : gir_method) =
  match (instance, copied, meth.instance_role, meth.instance_transfer) with
  | Object, false, Instance_in, TransferNone
  | Boxed_record, _, Instance_in, TransferNone ->
      None
  | Object, true, _, _ -> Some "an object can't be copied"
  | Other_record, _, _, _ -> Some "only an object or a boxed record can be kept"
  | ( (Object | Boxed_record),
      _,
      (Instance_in | Instance_filled | Instance_updated),
      _ ) ->
      Some "it changes or frees the value it is called on"

let method_borrow_error ~ctx ~instance (meth : gir_method) =
  let* { source; copied } = meth.borrows_from in
  let has_out_parameters =
    List.exists meth.parameters ~f:(fun (p : gir_param) ->
        not (Gir_type_pred.Gir_direction.is_in_only p.direction))
  in
  if meth.throws || has_out_parameters then
    Some "it has a result besides the one that borrows"
  else if not (holds_boxed ~ctx meth.return_type) then
    Some "it doesn't return a boxed record or a list of them"
  else
    match source with
    | Self -> instance_error ~instance ~copied meth
    | Parameter name -> parameter_error ~copied ~name meth.parameters

let constructor_borrow_error ~is_boxed (ctor : gir_constructor) =
  let* { source; copied } = ctor.borrows_from in
  if ctor.throws then Some "it has a result besides the one that borrows"
  else if not is_boxed then Some "it doesn't create a boxed record"
  else
    match source with
    | Self -> Some "a constructor isn't called on a value"
    | Parameter name -> parameter_error ~copied ~name ctor.ctor_parameters

let requires_error ~is_pointer_field (meth : gir_method) =
  let* field = meth.requires in
  if is_pointer_field field then None
  else Some (Fmt.str "there is no pointer field %s" field)

let kept_object_error ~ctx ~is_boxed (record : gir_record) =
  let* name = record.keeps_alive in
  let returns_borrowed_object (meth : gir_method) =
    String.equal meth.method_name name
    && List.is_empty meth.parameters
    && (not meth.throws)
    && (match meth.return_type.transfer_ownership with
      | TransferNone -> true
      | TransferFull | TransferContainer | TransferFloating -> false)
    &&
    match
      Type_mappings.find_type_mapping_for_gir_type ~ctx meth.return_type
    with
    | Some { transfer_strategy = Ts_gobject; _ } -> true
    | Some
        {
          transfer_strategy =
            ( Ts_boxed _ | Ts_value _ | Ts_value_pointers | Ts_plain_data
            | Ts_plain_pointers | Ts_c_owned | Ts_none | Ts_string | Ts_gvariant
            | Ts_gbytes | Ts_gerror );
          _;
        }
    | None ->
        false
  in
  if not is_boxed then Some "only a boxed record can keep an object alive"
  else if List.exists record.methods ~f:returns_borrowed_object then None
  else
    Some
      (Fmt.str
         "%s isn't a method without parameters that returns a borrowed object"
         name)

let find_error ~entity_name ~name ~error members =
  List.find_map members ~f:(fun member ->
      error member
      |> Option.map (fun reason ->
          (Fmt.str "%s.%s" entity_name (name member), reason)))

let method_name (meth : gir_method) = meth.method_name
let constructor_name (ctor : gir_constructor) = ctor.ctor_name
let first_some errors = List.find_map errors ~f:(fun error -> error ())

let object_error ~ctx ~entity_name ~constructors ~methods =
  let method_error meth =
    first_some
      [
        (fun () -> method_borrow_error ~ctx ~instance:Object meth);
        (fun () -> requires_error ~is_pointer_field:(fun _ -> false) meth);
      ]
  in
  first_some
    [
      (fun () ->
        find_error ~entity_name ~name:constructor_name constructors
          ~error:(constructor_borrow_error ~is_boxed:false));
      (fun () ->
        find_error ~entity_name ~name:method_name methods ~error:method_error);
    ]

let record_error ~ctx (record : gir_record) =
  let is_boxed = Record_fields.is_boxed_pointer ~ctx record in
  let instance = if is_boxed then Boxed_record else Other_record in
  let is_pointer_field name =
    is_boxed
    && List.exists record.fields ~f:(fun (field : gir_record_field) ->
        String.equal field.field_name name
        && Option.fold field.field_type ~none:false
             ~some:Gir_type_pred.is_pointer)
  in
  let method_error meth =
    first_some
      [
        (fun () -> method_borrow_error ~ctx ~instance meth);
        (fun () -> requires_error ~is_pointer_field meth);
      ]
  in
  let entity_name = record.record_name in
  first_some
    [
      (fun () ->
        kept_object_error ~ctx ~is_boxed record
        |> Option.map (fun reason -> (entity_name, reason)));
      (fun () ->
        find_error ~entity_name ~name:constructor_name record.constructors
          ~error:(constructor_borrow_error ~is_boxed));
      (fun () ->
        find_error ~entity_name ~name:method_name record.methods
          ~error:method_error);
    ]

let error ~ctx =
  first_some
    [
      (fun () -> List.find_map ctx.records ~f:(record_error ~ctx));
      (fun () ->
        List.find_map ctx.classes ~f:(fun (cls : gir_class) ->
            object_error ~ctx ~entity_name:cls.class_name
              ~constructors:cls.constructors ~methods:cls.methods));
      (fun () ->
        List.find_map ctx.interfaces ~f:(fun (intf : gir_interface) ->
            object_error ~ctx ~entity_name:intf.interface_name ~constructors:[]
              ~methods:intf.methods));
    ]
