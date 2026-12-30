(* Class-specific type resolution functions
   This module contains layer 2 type resolution: resolve_ocaml_type, resolve_layer2_class_ref,
   and class_gen-specific logic for polymorphic types and structural types.
 *)

open StdLabels
open Types

(* Use Class_gen_helpers for shared functions
   Note: open StdLabels is needed here despite Class_gen_helpers having it,
   because opens don't propagate through include *)
include Class_gen_helpers

(** Qualify a layer 2 class type name (with _t suffix) with the module prefix
    when the class is from a different module. *)
let qualify_layer2_class_type ~current_layer2_module lc =
  if String.equal current_layer2_module lc.class_module then lc.class_type
  else lc.class_module ^ "." ^ lc.class_type

(** Like qualify_layer2_class but returns the bare class name (no _t suffix) for
    use in [new] expressions. *)
let qualify_layer2_class_name ~current_layer2_module lc =
  if String.equal current_layer2_module lc.class_module then lc.class_ml_name
  else lc.class_module ^ "." ^ lc.class_ml_name

let find_layer2_class_for_type ~ctx gir_type =
  match Type_mappings.find_type_mapping_for_gir_type ~ctx gir_type with
  | Some { layer2_class = Some lc; _ } -> Some lc
  | _ -> None

(** Resolve a GIR type to its layer 2 class type reference (with _t suffix).
    Returns the fully qualified type reference if found, or None if no mapping
    exists. If the class is in the current module, returns just the type name.
*)
let resolve_layer2_class_ref ~ctx ~current_layer2_module ~(gir_type : gir_type)
    =
  find_layer2_class_for_type ~ctx gir_type
  |> Option.map (qualify_layer2_class_type ~current_layer2_module)

(** Like resolve_layer2_class_ref but returns the class name (without _t
    suffix), for use in [new] expressions. *)
let resolve_layer2_class_name ~ctx ~current_layer2_module ~(gir_type : gir_type)
    =
  find_layer2_class_for_type ~ctx gir_type
  |> Option.map (qualify_layer2_class_name ~current_layer2_module)

type container = Bare | List_of | Array_of

type object_value = {
  class_type : string;
  class_name : string;
  accessor : string;
  container : container;
  nullable : bool;
}

let object_value ~ctx ~current_layer2_module ~nullable (gir_type : gir_type) =
  let container, element_type =
    match gir_type.array with
    | None -> (Bare, gir_type)
    | Some { element_type; _ } when Gir_type_pred.is_list gir_type ->
        (List_of, element_type)
    | Some { element_type; _ } -> (Array_of, element_type)
  in
  find_layer2_class_for_type ~ctx element_type
  |> Option.map (fun lc ->
      {
        class_type = qualify_layer2_class_type ~current_layer2_module lc;
        class_name = qualify_layer2_class_name ~current_layer2_module lc;
        accessor = lc.class_layer1_accessor;
        container;
        nullable;
      })

let class_object_value ~ctx ~current_layer2_module ~nullable gir_type =
  match object_value ~ctx ~current_layer2_module ~nullable gir_type with
  | Some { container = Array_of; _ } | None -> None
  | Some { container = Bare | List_of; _ } as value -> value

let object_type { class_type; container; nullable; _ } =
  let contained =
    match container with
    | Bare -> class_type
    | List_of -> class_type ^ " list"
    | Array_of -> class_type ^ " array"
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

let to_layer1 value expr =
  match value with
  | { container = Bare; nullable = false; accessor; _ } ->
      Fmt.str "%s#%s" expr accessor
  | { accessor; _ } ->
      Fmt.str "%s %s"
        (mapper value ~convert:(Fmt.str "fun c -> c#%s" accessor))
        expr

let to_layer2 ~throws value expr =
  match value with
  | { container = Bare; nullable = false; class_name; _ } when not throws ->
      Fmt.str "new %s (%s)" class_name expr
  | { class_name; _ } ->
      let mapper =
        mapper value ~convert:(Fmt.str "fun ret -> new %s ret" class_name)
      in
      if throws then Fmt.str "Result.map (%s) (%s)" mapper expr
      else Fmt.str "%s (%s)" mapper expr

(** Resolve a GIR type to its OCaml type string. Returns the OCaml type
    representation with proper nullable handling. Returns None if no type
    mapping exists. *)
let resolve_ocaml_type ~ctx ~current_layer2_module ~(gir_type : gir_type) =
  match
    class_object_value ~ctx ~current_layer2_module ~nullable:gir_type.nullable
      gir_type
  with
  | Some value -> Some (object_type value)
  | None ->
      Type_mappings.find_type_mapping_for_gir_type ~ctx gir_type
      |> Option.map (fun mapping ->
          if gir_type.nullable then mapping.ocaml_type ^ " option"
          else mapping.ocaml_type)

let map_param_sig ~ctx ~same_cluster_classes:_ ~current_layer2_module p =
  (* Regular type *)
  let gir_type =
    { p.param_type with nullable = p.nullable || p.param_type.nullable }
  in
  resolve_ocaml_type ~ctx ~current_layer2_module ~gir_type
  |> require_type ~location:"map_param_sig.type_resolution"
       ~gir_type_name:gir_type.name

(* No longer needed - class types are used directly without # prefix.
   Kept as identity function for API compatibility. *)
let convert_to_partial_object_type ~ctx:_ ~current_layer2_module:_
    ~same_cluster_classes:_ ~param_info:_ type_str =
  type_str
