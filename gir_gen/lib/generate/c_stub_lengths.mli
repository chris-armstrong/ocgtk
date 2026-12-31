(** Generates the C code that gives a C function the lengths of its array and
    string arguments.

    The generators of method and constructor stubs call {!of_parameters} with
    the parameters of the function they wrap. They write the {!checks} at the
    start of the stub, and pass the {!expression} for each length parameter in
    the C call.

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

val expression : t -> param_index:int -> string option
(** What to pass for the parameter at [param_index], if it is the length of an
    array or a string. The length of an array is a variable that the array's
    conversion declares. *)

val checks : c_identifier:string -> t -> string list
(** C statements that raise [Invalid_argument] when an array does not have its
    fixed size, or when arrays that share a length parameter differ in length.
    They must run before anything is allocated.
    @raise Failure if an array that shares its length parameter is nullable. *)
