(** Results that point into the value they came from.

    The GIR says who frees a result, but not that it is only valid while
    something else is alive. The overrides [(borrows_from ...)] and
    [(requires ...)] on a method or a constructor say so. {!error} rejects the
    ones that the generated stub couldn't honour, so that a mistake in an
    override file can't leave a stub unsafe. {!Generate.C_stub_borrow} writes
    the C code for the others.

    Finding the functions that need an override is up to whoever writes the
    override file. *)

val error : ctx:Types.generation_context -> (string * string) option
(** The first such override that doesn't fit its function, as the name of the
    function and the reason. *)
