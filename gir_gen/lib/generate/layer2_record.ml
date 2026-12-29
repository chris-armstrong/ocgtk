(* Layer2_record — see layer2_record.mli for the contract. *)

open StdLabels
open Gen_buffer
open Types

let generated_header = "(* GENERATED CODE - DO NOT EDIT *)\n\n"

(* ========== Values that hold objects ========== *)

type container = Bare | List_of | Array_of

type object_value = {
  layer2 : ocaml_class;
  container : container;
  nullable : bool;
}
(** A parameter or result that is an object, or a list or array of them. *)

let object_value ~ctx ~nullable (gir_type : gir_type) =
  let container, element_type =
    match gir_type.array with
    | None -> (Bare, gir_type)
    | Some { element_type; _ } when Gir_type_pred.is_list gir_type ->
        (List_of, element_type)
    | Some { element_type; _ } -> (Array_of, element_type)
  in
  Class_gen_type_resolution.find_layer2_class_for_type ~ctx element_type
  |> Option.map (fun layer2 -> { layer2; container; nullable })

let object_type { layer2; container; nullable } =
  let element = layer2.class_module ^ "." ^ layer2.class_type in
  let contained =
    match container with
    | Bare -> element
    | List_of -> element ^ " list"
    | Array_of -> element ^ " array"
  in
  if nullable then contained ^ " option" else contained

(* The function that applies [convert] to each object of a value *)
let mapper { container; nullable; _ } ~convert =
  let contained =
    match container with
    | Bare -> convert
    | List_of -> Fmt.str "List.map (%s)" convert
    | Array_of -> Fmt.str "Array.map (%s)" convert
  in
  if nullable then Fmt.str "Option.map (%s)" contained else contained

let layer2_mapper value =
  mapper value
    ~convert:
      (Fmt.str "new %s.%s" value.layer2.class_module value.layer2.class_ml_name)

let to_layer1 value name =
  let accessor = value.layer2.class_layer1_accessor in
  match value with
  | { container = Bare; nullable = false; _ } -> Fmt.str "%s#%s" name accessor
  | { container = Bare | List_of | Array_of; _ } ->
      Fmt.str "%s %s"
        (mapper value ~convert:(Fmt.str "fun o -> o#%s" accessor))
        name

(* ========== Functions ========== *)

type value = { ocaml_type : string; objects : object_value option }

type wrapped_function = {
  name : string;
  has_self : bool;  (** A method, whose first argument is the record. *)
  params : (string * value) list;
  results : value list;
      (** The return value, unless it is [unit], then the out parameters. *)
  throws : bool;
}

let has_objects { objects; _ } = Option.is_some objects

(* Every type is read from the layer 1 mapping, except the ones that hold
   objects. *)
let value ~ctx ~class_name ~nullable gir_type =
  let objects = object_value ~ctx ~nullable gir_type in
  let ocaml_type =
    match objects with
    | Some value -> object_type value
    | None ->
        Layer1.Layer1_helpers.map_gir_type_to_ocaml ~ctx ~class_name ~gir_type
          ~is_nullable:nullable
  in
  { ocaml_type; objects }

let param_value ~ctx ~class_name (param : gir_param) =
  value ~ctx ~class_name ~nullable:param.nullable param.param_type

let named_param ~ctx ~class_name (param : gir_param) =
  ( Utils.ocaml_parameter_name param.param_name,
    param_value ~ctx ~class_name param )

let of_method ~ctx ~class_name ~c_type (meth : gir_method) =
  let is_out (param : gir_param) =
    match param.direction with Out -> true | In | InOut -> false
  in
  let out_params, params = List.partition meth.parameters ~f:is_out in
  let return_value =
    if Utils.is_void_return_type meth.return_type then []
    else
      [
        value ~ctx ~class_name ~nullable:meth.return_type.nullable
          meth.return_type;
      ]
  in
  {
    name = Utils.ocaml_function_name ~class_name ~c_type meth.method_name;
    has_self = true;
    params = List.map params ~f:(named_param ~ctx ~class_name);
    results =
      return_value @ List.map out_params ~f:(param_value ~ctx ~class_name);
    throws = meth.throws;
  }

let of_constructor ~ctx ~class_name (ctor : gir_constructor) =
  {
    name = Utils.ocaml_constructor_name ~class_name ctor;
    has_self = false;
    params = List.map ctor.ctor_parameters ~f:(named_param ~ctx ~class_name);
    results = [ { ocaml_type = "t"; objects = None } ];
    throws = ctor.throws;
  }

let is_wrapped { params; results; _ } =
  List.exists params ~f:(fun (_, value) -> has_objects value)
  || List.exists results ~f:has_objects

let signature { name; has_self; params; results; throws } =
  let result =
    match results with
    | [] -> "unit"
    | _ ->
        String.concat ~sep:" * " (List.map results ~f:(fun v -> v.ocaml_type))
  in
  let result =
    if throws then Fmt.str "(%s, GError.t) result" result else result
  in
  Fmt.str "val %s : %s\n" name
    (String.concat ~sep:" -> "
       ((if has_self then [ "t" ] else [])
       @ List.map params ~f:(fun (_, v) -> v.ocaml_type)
       @ [ result ]))

(* The function from the layer 1 result to the layer 2 one, if they differ *)
let result_mapper results =
  if not (List.exists results ~f:has_objects) then None
  else
    match results with
    | [ { objects; _ } ] -> Option.map layer2_mapper objects
    | _ ->
        let names = List.mapi results ~f:(fun i _ -> Fmt.str "r%d" i) in
        let convert name { objects; _ } =
          Option.fold objects ~none:name ~some:(fun value ->
              Fmt.str "%s %s" (layer2_mapper value) name)
        in
        Some
          (Fmt.str "(fun (%s) -> (%s))"
             (String.concat ~sep:", " names)
             (String.concat ~sep:", " (List.map2 names results ~f:convert)))

let definition ~layer1_module { name; has_self; params; results; throws } =
  let self = if has_self then [ "self" ] else [] in
  let parameter (name, { ocaml_type; objects }) =
    if Option.is_some objects then Fmt.str "(%s : %s)" name ocaml_type else name
  in
  let argument (name, { objects; _ }) =
    Option.fold objects ~none:name ~some:(fun value ->
        Fmt.str "(%s)" (to_layer1 value name))
  in
  let call =
    String.concat ~sep:" "
      (((layer1_module ^ "." ^ name) :: self) @ List.map params ~f:argument)
  in
  let body =
    match result_mapper results with
    | None -> call
    | Some mapper when throws -> Fmt.str "Result.map (%s) (%s)" mapper call
    | Some mapper -> Fmt.str "%s (%s)" mapper call
  in
  Fmt.str "let %s =\n  %s\n\n"
    (String.concat ~sep:" " ((name :: self) @ List.map params ~f:parameter))
    body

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

let wrapped_functions ~ctx entity =
  List.map (constructors ~ctx entity) ~f:snd
  @ List.map (methods ~ctx entity) ~f:snd
  |> List.filter ~f:is_wrapped

let wraps_objects ~ctx entity =
  let ctx = Module_paths.main_library_ctx ctx in
  not (List.is_empty (wrapped_functions ~ctx entity))

let generate_implementation ~ctx entity =
  let ctx = Module_paths.main_library_ctx ctx in
  let layer1_module = layer1_module ~ctx entity in
  Fmt.str "%sinclude %s\n\n%s" generated_header layer1_module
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
         (Doc_emit.item_doc ~indent:""
            ~ret_shape:(Doc_translate.ret_shape_of_throws meth.throws)
            ~refs:(Doc_resolve.env_of_ctx ctx)
            ~context:Doc_translate.Member meth.doc)
         (signature func))
  else
    Layer1.Layer1_method.generate_method_decl ~ctx ~class_name ~c_type
      ~c_symbol_prefix:None ~buf meth

let explicit_interface ~ctx buf (entity : entity) =
  let class_name = entity.name in
  bprintf buf "type t = %s.t\n\n" (layer1_module ~ctx entity);
  Option.iter
    (fun _ -> Layer1.Layer1_main.generate_gtype_external ~ctx ~class_name buf)
    (entity_glib_get_type entity);
  List.iter (constructors ~ctx entity)
    ~f:(constructor_declaration ~ctx ~class_name buf);
  List.iter (methods ~ctx entity)
    ~f:(method_declaration ~ctx ~class_name ~c_type:entity.c_type buf)

let generate_interface ~ctx (entity : entity) =
  let ctx = Module_paths.main_library_ctx ctx in
  let wraps_objects = wraps_objects ~ctx entity in
  let buf = Buffer.create 4096 in
  Buffer.add_string buf generated_header;
  Entity_doc.l2_record
    ~refs:(Doc_resolve.env_of_ctx ctx)
    ~wraps_objects ~class_name:entity.name ~class_doc:entity.doc
  |> Option.iter (fun doc -> bprintf buf "%s\n\n" (Doc_emit.floating doc));
  if wraps_objects then explicit_interface ~ctx buf entity
  else
    bprintf buf "include module type of struct\n  include %s\nend\n"
      (layer1_module ~ctx entity);
  Buffer.contents buf
