(** Writes the C code that keeps a borrowed result valid.

    A stub whose C function returns a pointer into one of its arguments takes an
    owner of that argument, passes C the pointer inside the owner, and attaches
    the owner to the result. [ocgtk_owner] in [ocglib/wrappers.h] says what an
    owner is.

    Only for overrides that {!Borrowed_result.error} accepts. *)

val declaration :
  parameters:Types.gir_param list -> Types.borrow option -> string
(** Declares the owner. It has to be the last thing before the C call, because
    nothing frees the owner if a conversion raises. Empty without a source. *)

val instance_argument : Types.borrow option -> string -> string
(** The argument to use for the instance instead of the given one. *)

val arguments :
  parameters:Types.gir_param list ->
  Types.borrow option ->
  string list ->
  string list
(** Replaces the argument that the result borrows from. *)

val hold : Types.borrow option -> string -> string
(** [hold borrow result] is the expression that attaches the owner to the OCaml
    value [result]. *)

val check_required : c_type:string -> Types.gir_method -> string
(** Raises [Invalid_argument] if the field that the method requires is [NULL].
    Empty if it requires none. *)

val keeping : Types.gir_record -> string -> string
(** [keeping record result] is the C expression for a new OCaml value that keeps
    alive the object named by the record's [(keeps_alive ...)] override.
    [result] is the expression that converts the C variable [ptr] to OCaml.
    Returns [result] unchanged if the record doesn't have the override. *)

val kept_object_function : Types.gir_record -> string
(** The definition of the C helper that the code from {!keeping} calls to get
    the object from a record. Empty if the record doesn't have the override. *)

val copy_body : Types.gir_record -> string
(** The C body of the stub behind a record's [copy] function.

    With a [(keeps_alive ...)] override, the copy keeps the same object alive as
    the original. The stub takes that object from the original OCaml value where
    it can, rather than asking C for it. C can't always tell: once a buffer has
    changed, [gtk_text_iter_get_buffer] returns [NULL] for its old iterators. *)

val share_kept :
  ctx:Types.generation_context -> c_type:string -> Types.gir_method -> string
(** The extra statement in the stub of a method that copies another record of
    the same type into [self], such as [gtk_text_iter_assign]. It makes [self]
    keep the other record's object alive. Empty for any other method, and for a
    record without a [(keeps_alive ...)] override. *)
