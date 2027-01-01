(** Who has to free a value that passes between C and OCaml, for a value of any
    type.

    The answer depends on the kind of type ({!Types.transfer_strategy}) and on
    the ownership annotation in the GIR. From these, this module picks the C
    function that converts the value, and the reference to add if one is needed.
    {!Record_ownership} names the converters of a record. *)

val is_owned : Types.transfer_ownership -> bool
(** Whether a scalar value with this annotation belongs to the receiver. *)

val are_elements_owned : Types.transfer_ownership -> bool
(** Whether the elements of an array or list with this annotation belong to the
    receiver. *)

val is_consumed : Types.transfer_ownership -> bool
(** Whether C takes over an argument with this annotation. *)

val c_to_ml_converter : owned:bool -> Types.type_mapping -> string
(** The converter for a value of any type. For a record or a string it depends
    on the ownership: an owned string is freed once OCaml has its copy. *)

val element_to_ml : owned:bool -> Types.type_mapping -> string -> string
(** [element_to_ml ~owned mapping expr] converts an array or list element. The
    finaliser of a GObject or [GVariant] drops a reference, so a borrowed one
    gets its own. A string is never freed here, because the code that frees the
    array frees its strings too. *)

val ml_to_c_converter : consumed:bool -> Types.type_mapping -> string
(** The C function that converts an argument. [consumed] says that the C
    function being called takes ownership of the argument. C then gets a copy of
    a record or a string, or a new reference to an object, because the OCaml
    value still owns the original. *)

val ref_from_ml : string
(** The C function that converts an object argument and adds a reference for the
    C function being called to own. *)

val ref_statement :
  var:string ->
  transfer:Types.transfer_ownership ->
  Types.type_mapping ->
  string
(** The C statement that adds a reference to the object in [var] before it is
    converted to OCaml. The OCaml value needs a reference of its own, because
    its finalizer releases one. Empty if C already gave the caller a reference,
    and for a record, because its converter copies it or takes ownership of it.
*)
