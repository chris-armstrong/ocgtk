(** Generates the C code that gives a C function the lengths of its array and
    string arguments.

    {!C_stub_parameters} calls {!of_parameters} with the parameters of the
    function that a stub wraps. It writes the {!checks} at the start of the
    stub, and asks for the {!source} of each parameter.

    Most C functions take the length of an array as a parameter of its own.
    OCaml callers don't pass it (see {!Length_parameter}), so the generated stub
    measures the OCaml value. Other C functions expect an array of a fixed size.
    They have no parameter for it, so the stub checks the size instead.

    This covers only what goes into the C function. {!C_stub_method} and
    {!C_stub_method_out} handle the length of an array that comes out. *)

type t

val of_parameters : Types.gir_param list -> t
(** Finds the arrays with a length parameter or a fixed size, and the strings
    with a length parameter, among the parameters of a method or a constructor,
    without the instance. *)

type source =
  | Argument of string  (** The stub's own argument with this name *)
  | Length of string  (** A C expression for the length of an argument *)

val source : t -> param_index:int -> source option
(** Where the value of the parameter at [param_index] comes from. [None] if
    nothing goes into the function. The length of an array is a variable that
    the array's conversion declares. *)

val checks : c_identifier:string -> t -> string list
(** C statements that raise [Invalid_argument] when an array does not have its
    fixed size, or when arrays that share a length parameter differ in length.
    They must run before anything is allocated.
    @raise Failure if an array that shares its length parameter is nullable. *)
