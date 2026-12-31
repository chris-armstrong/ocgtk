(** Generates the C code that turns the arguments of a stub into the arguments
    of the C function it wraps.

    The generators of method and constructor stubs call {!convert} with the
    parameters of the function. They write the declarations before the C call
    and the cleanups after it, and pass the arguments in the call.

    A parameter that goes into the function is converted from OCaml. One that
    comes out of it is a C variable, and the stub passes its address. One that
    does both is a C variable that starts with the OCaml value. The length of an
    array or a string is not an OCaml argument, so it comes from
    {!C_stub_lengths}.

    This leaves out the instance of a method, and the conversion of what comes
    out of the function, which is in {!C_stub_method_out}. *)

type t = {
  declarations : string;  (** C code that has to run before the call *)
  arguments : string list;  (** What to pass to C, in order *)
  cleanups : string list;  (** C code that has to run after the call *)
}

val convert :
  ctx:Types.generation_context ->
  c_identifier:string ->
  Types.gir_param list ->
  t
(** [convert ~ctx ~c_identifier parameters] is the code for the C function
    [c_identifier].
    @raise Failure if a parameter can't be converted. *)
