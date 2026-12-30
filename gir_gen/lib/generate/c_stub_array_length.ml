(* C Stub Code Generation - Array Length Parameters *)

open Containers
open StdLabels
open Types

type linked_array = {
  length_index : int;
  arg_name : string;
  param_name : string;
  nullable : bool;
}

type t = linked_array list

let linked_array ~arg_index (p : gir_param) =
  match (p.direction, p.param_type.array) with
  | In, Some { length = Some length_index; _ } ->
      Some
        {
          length_index;
          arg_name = Fmt.str "arg%d" arg_index;
          param_name = p.param_name;
          nullable = p.nullable || p.param_type.nullable;
        }
  | In, (Some { length = None; _ } | None) | (Out | InOut), _ -> None

let of_parameters parameters =
  List.fold_left parameters ~init:(1, [])
    ~f:(fun (arg_index, arrays) (p : gir_param) ->
      match p.direction with
      | Out -> (arg_index, arrays)
      | In | InOut ->
          (arg_index + 1, Option.to_list (linked_array ~arg_index p) @ arrays))
  |> snd |> List.rev

let variable arrays ~param_index =
  List.find_opt arrays ~f:(fun array -> array.length_index = param_index)
  |> Option.map (fun array -> array.arg_name ^ "_length")

let check ~c_identifier first array =
  if first.nullable || array.nullable then
    Fmt.failwith "%s: nullable arrays share a length parameter" c_identifier;
  Fmt.str "ml_check_array_length(%s, caml_array_length(%s), \"%s.%s\");"
    array.arg_name first.arg_name c_identifier array.param_name

let checks ~c_identifier arrays =
  List.filter_map arrays ~f:(fun array ->
      List.find_opt arrays ~f:(fun other ->
          other.length_index = array.length_index)
      |> Option.filter (fun first ->
          not (String.equal first.arg_name array.arg_name))
      |> Option.map (fun first -> check ~c_identifier first array))
