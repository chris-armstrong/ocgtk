(* Layer2_record — see layer2_record.mli for the contract. *)

open StdLabels
open Gen_buffer
open Types
module Resolution = Class_gen_type_resolution
module Layer1_helpers = Layer1.Layer1_helpers

(* ========== Functions ========== *)

type value = { ocaml_type : string; objects : Resolution.object_value option }

type wrapped_function = {
  name : string;
  has_self : bool;  (** A method, whose first argument is the record. *)
  params : (string * value) list;
  results : value list;
      (** The return value, unless it is [unit], then the out parameters. *)
  throws : bool;
  optional : bool;  (** The results are in an [option]. *)
}

let has_objects { objects; _ } = Option.is_some objects

(* Every type is read from the layer 1 mapping, except the ones that hold
   objects. *)
let value ~ctx ~class_name ~nullable gir_type =
  let objects =
    Resolution.object_value ~ctx ~nullable
      ~current_layer2_module:(Module_paths.layer2_module_name class_name)
      gir_type
  in
  let ocaml_type =
    match objects with
    | Some value -> Resolution.object_type value
    | None ->
        Layer1_helpers.map_gir_type_to_ocaml ~ctx ~class_name ~gir_type
          ~is_nullable:nullable
  in
  { ocaml_type; objects }

let param_value ~ctx ~class_name (param : gir_param) =
  value ~ctx ~class_name ~nullable:param.nullable param.param_type

let named_param ~ctx ~class_name (param : gir_param) =
  ( Utils.ocaml_parameter_name param.param_name,
    param_value ~ctx ~class_name param )

let self_value = { ocaml_type = "t"; objects = None }

let of_method ~ctx ~class_name ~c_type (meth : gir_method) =
  let params, out_params =
    List.partition (Length_parameter.filtered_method_parameters meth)
      ~f:(fun (param : gir_param) ->
        Gir_type_pred.Gir_direction.is_in param.direction)
  in
  let is_filled = Method_instance.is_filled meth in
  let return_value =
    if is_filled || Utils.is_void_return_type meth.return_type then []
    else
      [
        value ~ctx ~class_name ~nullable:meth.return_type.nullable
          meth.return_type;
      ]
  in
  let changed_record =
    match meth.instance_role with
    | Instance_in -> []
    | Instance_updated | Instance_filled -> [ self_value ]
  in
  {
    name = Utils.ocaml_function_name ~class_name ~c_type meth.method_name;
    has_self = not is_filled;
    params = List.map params ~f:(named_param ~ctx ~class_name);
    results =
      return_value @ changed_record
      @ List.map out_params ~f:(param_value ~ctx ~class_name);
    throws = meth.throws;
    optional = Method_instance.is_optional meth;
  }

let of_constructor ~ctx ~class_name (ctor : gir_constructor) =
  {
    name = Utils.ocaml_constructor_name ~class_name ctor;
    has_self = false;
    params =
      List.map
        (Length_parameter.filtered_constructor_parameters ctor)
        ~f:(named_param ~ctx ~class_name);
    results = [ self_value ];
    throws = ctor.throws;
    optional = false;
  }

let of_getter ~ctx ~class_name (field : Value_record.field) name =
  let result =
    match field.gir.field_type with
    | Some gir_type -> value ~ctx ~class_name ~nullable:field.is_option gir_type
    | None -> { ocaml_type = Value_record.field_type field; objects = None }
  in
  {
    name;
    has_self = true;
    params = [];
    results = [ result ];
    throws = false;
    optional = false;
  }

let is_wrapped { params; results; _ } =
  List.exists params ~f:(fun (_, value) -> has_objects value)
  || List.exists results ~f:has_objects

let signature { name; has_self; params; results; throws; optional } =
  let result =
    List.map results ~f:(fun v -> v.ocaml_type)
    |> Layer1_helpers.combine_return_and_out_types "unit"
    |> Layer1_helpers.result_type ~optional ~throws
  in
  Fmt.str "val %s : %s\n" name
    (String.concat ~sep:" -> "
       ((if has_self then [ "t" ] else [])
       @ List.map params ~f:(fun (_, v) -> v.ocaml_type)
       @ [ result ]))

(* The layer 1 call [call], with the objects in its results converted *)
let results_to_layer2 ~throws ~optional results call =
  match results with
  | [ { objects = Some value; _ } ] when not optional ->
      Resolution.to_layer2 ~throws value call
  | _ when not (List.exists results ~f:has_objects) -> call
  | _ ->
      let names = List.mapi results ~f:(fun i _ -> Fmt.str "r%d" i) in
      let convert name { objects; _ } =
        Option.fold objects ~none:name ~some:(fun value ->
            Resolution.to_layer2 ~throws:false value name)
      in
      Fmt.str "%s(fun (%s) -> (%s)) (%s)"
        (if throws then "Result.map "
         else if optional then "Option.map "
         else "")
        (String.concat ~sep:", " names)
        (String.concat ~sep:", " (List.map2 names results ~f:convert))
        call

let definition ~layer1_module
    { name; has_self; params; results; throws; optional } =
  let self = if has_self then [ "self" ] else [] in
  let parameter (name, { ocaml_type; objects }) =
    if Option.is_some objects then Fmt.str "(%s : %s)" name ocaml_type else name
  in
  let argument (name, { objects; _ }) =
    Option.fold objects ~none:name ~some:(fun value ->
        Fmt.str "(%s)" (Resolution.to_layer1 value name))
  in
  let call =
    String.concat ~sep:" "
      (((layer1_module ^ "." ^ name) :: self) @ List.map params ~f:argument)
  in
  Fmt.str "let %s =\n  %s\n\n"
    (String.concat ~sep:" " ((name :: self) @ List.map params ~f:parameter))
    (results_to_layer2 ~throws ~optional results call)

(* ========== Modules ========== *)

let layer1_module ~ctx (entity : entity) =
  Module_paths.same_ns_layer1_module ~ctx entity.name

(* Each constructor and method the record emits, in layer 1's order. *)
let constructors ~ctx (entity : entity) =
  Emitted_members.constructors ~ctx entity.constructors
  |> List.map ~f:(fun ctor ->
      (ctor, of_constructor ~ctx ~class_name:entity.name ctor))

let methods ~ctx (entity : entity) =
  Emitted_members.l1_methods ~ctx
    ~entity_kind:(Filtering.entity_kind_of_entity entity)
    entity.methods
  |> List.rev_map ~f:(fun meth ->
      (meth, of_method ~ctx ~class_name:entity.name ~c_type:entity.c_type meth))

let accessors ~ctx (entity : entity) =
  Record_accessors.find ~ctx ~c_type:entity.c_type

let getters ~ctx (entity : entity) =
  (accessors ~ctx entity).accessors
  |> List.filter_map ~f:(fun { Record_accessors.field; getter; _ } ->
      Option.map
        (fun name ->
          (field, name, of_getter ~ctx ~class_name:entity.name field name))
        getter)

let wrapped_functions ~ctx entity =
  List.map (constructors ~ctx entity) ~f:snd
  @ List.map (methods ~ctx entity) ~f:snd
  @ List.map (getters ~ctx entity) ~f:(fun (_, _, func) -> func)
  |> List.filter ~f:is_wrapped

let wraps_objects ~ctx entity =
  let ctx = Module_paths.main_library_ctx ctx in
  not (List.is_empty (wrapped_functions ~ctx entity))

let generate_implementation ~ctx entity =
  let ctx = Module_paths.main_library_ctx ctx in
  let layer1_module = layer1_module ~ctx entity in
  Fmt.str "%sinclude %s\n\n%s" Common.generated_header layer1_module
    (wrapped_functions ~ctx entity
    |> List.map ~f:(definition ~layer1_module)
    |> String.concat ~sep:"")

(* A function that is not wrapped keeps its layer 1 [external] declaration, so
   calling it through this module costs nothing extra. *)
let constructor_declaration ~ctx ~class_name buf (ctor, func) =
  if is_wrapped func then
    bprintf buf "%s\n"
      (Doc_emit.around
         (Entity_doc.constructor
            ~refs:(Doc_resolve.env_of_ctx ctx)
            ~class_name ctor)
         (signature func))
  else
    Layer1.Layer1_constructor.generate_constructor_decl ~ctx ~class_name ~buf
      ctor

let method_declaration ~ctx ~class_name ~c_type buf ((meth : gir_method), func)
    =
  if is_wrapped func then
    bprintf buf "%s\n"
      (Doc_emit.around
         (Entity_doc.method_ ~refs:(Doc_resolve.env_of_ctx ctx) meth)
         (signature func))
  else
    Layer1.Layer1_method.generate_method_decl ~ctx ~class_name ~c_type
      ~c_symbol_prefix:None ~buf meth

let getter_declaration ~ctx ~class_name buf (field, name, func) =
  if is_wrapped func then
    bprintf buf "%s\n"
      (Doc_emit.around
         (Layer1.Layer1_record_accessors.getter_doc ~ctx field)
         (signature func))
  else Layer1.Layer1_record_accessors.getter ~ctx ~class_name ~buf field name

let explicit_interface ~ctx buf (entity : entity) =
  let class_name = entity.name in
  let layer1_type = layer1_module ~ctx entity ^ ".t" in
  (match Value_record.find ~ctx ~c_type:entity.c_type with
  | Some record ->
      Layer1.Layer1_value_record.generate ~ctx
        ~output_mode:Layer1_helpers.Interface ~manifest:layer1_type record buf
  | None -> bprintf buf "type t = %s\n\n" layer1_type);
  Option.iter
    (fun _ -> Layer1.Layer1_main.generate_gtype_external ~ctx ~class_name buf)
    (entity_glib_get_type entity);
  List.iter (constructors ~ctx entity)
    ~f:(constructor_declaration ~ctx ~class_name buf);
  List.iter (methods ~ctx entity)
    ~f:(method_declaration ~ctx ~class_name ~c_type:entity.c_type buf);
  List.iter (getters ~ctx entity) ~f:(getter_declaration ~ctx ~class_name buf);
  accessors ~ctx entity
  |> Layer1.Layer1_record_accessors.setters ~ctx
       ~output_mode:Layer1_helpers.Interface ~class_name ~buf

let generate_interface ~ctx (entity : entity) =
  let ctx = Module_paths.main_library_ctx ctx in
  let wraps_objects = wraps_objects ~ctx entity in
  let buf = Buffer.create 4096 in
  Buffer.add_string buf Common.generated_header;
  Entity_doc.l2_record
    ~refs:(Doc_resolve.env_of_ctx ctx)
    ~wraps_objects ~class_name:entity.name ~class_doc:entity.doc
  |> Doc_emit.floating_item |> Buffer.add_string buf;
  if wraps_objects then explicit_interface ~ctx buf entity
  else
    bprintf buf "include module type of struct\n  include %s\nend\n"
      (layer1_module ~ctx entity);
  Buffer.contents buf
