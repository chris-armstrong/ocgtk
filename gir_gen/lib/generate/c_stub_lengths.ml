(* C Stub Code Generation - Array and String Lengths *)

open Containers
open StdLabels
open Types

type source = Argument of string | Length of string
type length = Parameter of int | Fixed of int

type sized_array = {
  length : length;
  arg_name : string;
  param_name : string;
  nullable : bool;
}

type argument = { param_index : int; stub_name : string; param : gir_param }

type t = {
  arguments : argument list;
  string_lengths : string_length option list;
  arrays : sized_array list;
}

let length : gir_array -> length option = function
  | { length = Some param_index; _ } -> Some (Parameter param_index)
  | { length = None; fixed_size = Some size; _ } -> Some (Fixed size)
  | { length = None; fixed_size = None; _ } -> None

let sized_array { stub_name; param = p; _ } =
  match p.direction with
  | Out | InOut -> None
  | In ->
      Option.bind p.param_type.array length
      |> Option.map (fun length ->
          {
            length;
            arg_name = stub_name;
            param_name = p.param_name;
            nullable = Gir_type_pred.is_nullable_param p;
          })

(* The parameters that OCaml passes, with their names in the stub *)
let arguments parameters =
  List.mapi parameters ~f:(fun param_index param -> (param_index, param))
  |> List.filter ~f:(fun (param_index, (p : gir_param)) ->
      Gir_type_pred.Gir_direction.is_in p.direction
      && not (Length_parameter.is_length parameters ~param_index))
  |> List.mapi ~f:(fun i (param_index, param) ->
      { param_index; stub_name = Fmt.str "arg%d" (i + 1); param })

let of_parameters parameters =
  let arguments = arguments parameters in
  {
    arguments;
    string_lengths = List.map parameters ~f:(fun (p : gir_param) -> p.length_of);
    arrays = List.filter_map arguments ~f:sized_array;
  }

let has_length_parameter ~param_index array =
  match array.length with
  | Parameter index -> index = param_index
  | Fixed _ -> false

let array_length { arrays; _ } ~param_index =
  List.find_opt arrays ~f:(has_length_parameter ~param_index)
  |> Option.map (fun array -> array.arg_name ^ "_length")

let string_length_expr length_unit ~value =
  let bytes = Fmt.str "caml_string_length(%s)" value in
  match length_unit with
  | Bytes -> bytes
  | Characters -> Fmt.str "g_utf8_strlen(String_val(%s), %s)" value bytes

let argument_at { arguments; _ } index =
  List.find_opt arguments ~f:(fun { param_index; _ } -> param_index = index)

let string_length lengths ~param_index =
  let ( let* ) = Option.bind in
  let* { string_index; length_unit } =
    List.nth_opt lengths.string_lengths param_index |> Option.flatten
  in
  let* { stub_name = arg_name; param; _ } = argument_at lengths string_index in
  if Gir_type_pred.is_nullable_param param then
    let value = Fmt.str "Some_val(%s)" arg_name in
    Some
      (Fmt.str "(Is_some(%s) ? %s : 0)" arg_name
         (string_length_expr length_unit ~value))
  else Some (string_length_expr length_unit ~value:arg_name)

let source lengths ~param_index =
  match argument_at lengths param_index with
  | Some { stub_name; _ } -> Some (Argument stub_name)
  | None ->
      Option.or_lazy
        ~else_:(fun () -> string_length lengths ~param_index)
        (array_length lengths ~param_index)
      |> Option.map (fun expression -> Length expression)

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

let checks ~c_identifier { arrays; _ } =
  List.filter_map arrays ~f:(fun array ->
      match array.length with
      | Fixed size -> Some (check_fixed ~c_identifier ~size array)
      | Parameter param_index ->
          List.find_opt arrays ~f:(has_length_parameter ~param_index)
          |> Option.filter (fun first ->
              not (String.equal first.arg_name array.arg_name))
          |> Option.map (fun first -> check_shared ~c_identifier first array))
