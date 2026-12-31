open Containers
open StdLabels
open Types

let has_length ~param_index (gir_type : gir_type) =
  Option.bind gir_type.array (fun (array : gir_array) -> array.length)
  |> Option.exists (fun length_index -> length_index = param_index)

let is_length_of ~param_index direction (param : gir_param) =
  match (direction, param.direction) with
  | In, In | Out, Out -> has_length ~param_index param.param_type
  | In, (Out | InOut) | Out, (In | InOut) | InOut, _ -> false

let is_length ?return_type parameters ~param_index =
  match List.nth_opt parameters param_index with
  | None -> false
  | Some { length_of = Some _; _ } -> true
  | Some ({ direction; _ } : gir_param) -> (
      List.exists parameters ~f:(is_length_of ~param_index direction)
      ||
      match direction with
      | Out -> Option.exists (has_length ~param_index) return_type
      | In | InOut -> false)

let without_lengths ?return_type parameters =
  List.filteri parameters ~f:(fun param_index _ ->
      not (is_length ?return_type parameters ~param_index))

let filtered_method_parameters (meth : gir_method) =
  without_lengths ~return_type:meth.return_type meth.parameters

let filtered_constructor_parameters (ctor : gir_constructor) =
  without_lengths ctor.ctor_parameters
