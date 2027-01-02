(** Chooses the C functions that generated code uses to convert a value between
    C and OCaml, so that the value is freed exactly once.

    The modules that generate stubs call this for each argument and result. They
    call {!c_to_ml_converter} for a result, {!element_to_ml} for an item of an
    array or list, and {!ml_to_c_converter} for an argument. For a result they
    also write {!ref_statement} before the conversion.

    Each GIR value says whether its receiver has to free it. The functions here
    take that as [owned], for a value that OCaml receives, or [consumed], for
    one that C receives. {!is_owned}, {!are_elements_owned} and {!is_consumed}
    read it from the GIR.

    When the receiver may not free the original, a record is copied and an
    object gets another reference. OCaml always copies a string, and frees the
    original if it is [owned].

    The names of a record's converters are in {!Record_ownership}. Freeing an
    array or a list is up to [C_stub_array_conv] and [C_stub_list_conv]. *)

val is_owned : Types.transfer_ownership -> bool
(** Whether a scalar value with this annotation belongs to the receiver. *)

val are_elements_owned : Types.transfer_ownership -> bool
(** Whether the elements of an array or list with this annotation belong to the
    receiver. *)

val is_consumed : Types.transfer_ownership -> bool
(** Whether C takes over an argument with this annotation. *)

val c_to_ml_converter : owned:bool -> Types.type_mapping -> string
(** The C function that converts a value to OCaml. *)

val element_to_ml : owned:bool -> Types.type_mapping -> string -> string
(** [element_to_ml ~owned mapping expr] is the C expression that converts an
    array or list element. It never frees a string, because the code that frees
    the array does. *)

val ml_to_c_converter : consumed:bool -> Types.type_mapping -> string
(** The C function that converts an argument. *)

val ref_from_ml : string
(** The {!ml_to_c_converter} for an object that C takes over. *)

val ref_statement :
  var:string ->
  transfer:Types.transfer_ownership ->
  Types.type_mapping ->
  string
(** The C statement that adds a reference to the object in [var] for the OCaml
    value to release, or nothing if C already gave us one. *)
