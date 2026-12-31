(** The fields of a value record: an OCaml record that holds a C struct's
    fields, converted at each call. See {!Record_ownership.is_value_record}. *)

type element =
  | Scalar of {
      mapping : Types.type_mapping;
      range : (string * string) option;
          (** The C expressions for the least and greatest value the field
              holds, when its OCaml type is a plain [int]. *)
    }
  | Flag  (** A one-bit field, a [bool] in OCaml. *)
  | Nested of Types.type_mapping  (** A struct inside this one. *)

type pointer =
  | String
  | String_array
  | Reference of Types.type_mapping
      (** A GObject or boxed record. OCaml gets its own reference or copy, and C
          is lent the pointer. *)
  | Reference_array of Types.type_mapping
      (** Ends with [NULL]. Only read through an accessor. *)
  | Counted_array of { length : string; element : element }
      (** The struct's field [length] holds the number of elements. Only used
          through an accessor. *)

type shape =
  | One of element
  | Fixed_array of { size : int; element : element }
  | Pointer of pointer
      (** A [NULL] array is an empty one in OCaml. A [NULL] string or reference
          is [None], unless the field is [field_non_null]. *)

type field = {
  gir : Types.gir_record_field;
  name : string;  (** The OCaml field name. *)
  ocaml_type : string;  (** Without the [option], if [is_option]. *)
  is_option : bool;
  shape : shape;
}

val find :
  ctx:Types.generation_context -> c_type:string -> Types.gir_record option
(** The value record of the current namespace with this C type. *)

val fields : ctx:Types.generation_context -> Types.gir_record -> field list
(** In declaration order.

    @raise Failure
      for a field with a type the generator can't map, or a [non_null] that has
      no effect on its type. *)

val accessible_field : ctx:Types.generation_context -> Record_fields.t -> field
(** A field of a record that is a C pointer.

    @raise Failure as {!fields} does. *)

val field_type : field -> string
(** The field's OCaml type, with the [option]. *)

val required_version :
  ctx:Types.generation_context -> field -> (string * string) option
(** The library namespace and version that first has the field. *)

val is_flat : field list -> bool
(** Whether OCaml stores the record as a block of unboxed floats, as it does
    when every field is a [float]. *)

type default = { ml : string; c : string }
(** A default written as an OCaml expression, and as a C expression: a [double]
    for a [float] field, and a [value] for any other. *)

val default : field -> default option
(** The override file's [(default ...)] for the field. Without one, a
    [String_array] is empty.

    @raise Failure when it doesn't fit the field's type. *)
