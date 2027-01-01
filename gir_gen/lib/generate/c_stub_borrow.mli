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
(** The C code for a record's [copy] function.

    Some records are only usable while another object exists. An iterator needs
    its text buffer, for example, so the OCaml value of an iterator also keeps
    the buffer from being freed. A copy has to do the same.

    The code finds the buffer by looking at what the original OCaml value keeps.
    It only asks GTK if the original keeps nothing, because GTK can't always
    answer: once the text has changed, [gtk_text_iter_get_buffer] returns [NULL]
    for iterators made before the change. *)

val share_kept :
  ctx:Types.generation_context -> c_type:string -> Types.gir_method -> string
(** Extra C code for a method that overwrites one record with another, such as
    [gtk_text_iter_assign]. Afterwards, the overwritten iterator belongs to the
    other iterator's buffer, so its OCaml value has to keep that buffer from
    being freed instead of its old one. Empty for every other method, and for
    records that don't depend on another object. *)
