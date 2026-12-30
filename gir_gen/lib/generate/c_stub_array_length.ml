(* C Stub Code Generation - Array Lengths *)

open Containers
open StdLabels
open Types

type length = Parameter of int | Fixed of int

type sized_array = {
  length : length;
  arg_name : string;
  param_name : string;
  nullable : bool;
}

type t = sized_array list

let length : gir_array -> length option = function
  | { length = Some param_index; _ } -> Some (Parameter param_index)
  | { length = None; fixed_size = Some size; _ } -> Some (Fixed size)
  | { length = None; fixed_size = None; _ } -> None

let sized_array ~arg_index (p : gir_param) =
  match p.direction with
  | Out | InOut -> None
  | In ->
      Option.bind p.param_type.array length
      |> Option.map (fun length ->
          {
            length;
            arg_name = Fmt.str "arg%d" arg_index;
            param_name = p.param_name;
            nullable = p.nullable || p.param_type.nullable;
          })

let of_parameters parameters =
  List.mapi parameters ~f:(fun param_index p -> (param_index, p))
  |> List.fold_left ~init:(1, [])
       ~f:(fun (arg_index, arrays) (param_index, (p : gir_param)) ->
         match p.direction with
         | In when Array_length.is_length parameters ~param_index ->
             (arg_index, arrays)
         | Out -> (arg_index, arrays)
         | In | InOut ->
             (arg_index + 1, Option.to_list (sized_array ~arg_index p) @ arrays))
  |> snd |> List.rev

let has_length_parameter ~param_index array =
  match array.length with
  | Parameter index -> index = param_index
  | Fixed _ -> false

let variable arrays ~param_index =
  List.find_opt arrays ~f:(has_length_parameter ~param_index)
  |> Option.map (fun array -> array.arg_name ^ "_length")

let check ~c_identifier ~value ~expected array =
  Fmt.str "ml_check_array_length(%s, %s, \"%s.%s\");" value expected
    c_identifier array.param_name

let check_fixed ~c_identifier ~size array =
  let check = check ~c_identifier ~expected:(Int.to_string size) array in
  if array.nullable then
    Fmt.str "if (Is_some(%s)) %s" array.arg_name
      (check ~value:(Fmt.str "Some_val(%s)" array.arg_name))
  else check ~value:array.arg_name

let check_shared ~c_identifier first array =
  if first.nullable || array.nullable then
    Fmt.failwith "%s: nullable arrays share a length parameter" c_identifier;
  check ~c_identifier ~value:array.arg_name
    ~expected:(Fmt.str "caml_array_length(%s)" first.arg_name)
    array

let checks ~c_identifier arrays =
  List.filter_map arrays ~f:(fun array ->
      match array.length with
      | Fixed size -> Some (check_fixed ~c_identifier ~size array)
      | Parameter param_index ->
          List.find_opt arrays ~f:(has_length_parameter ~param_index)
          |> Option.filter (fun first ->
              not (String.equal first.arg_name array.arg_name))
          |> Option.map (fun first -> check_shared ~c_identifier first array))
