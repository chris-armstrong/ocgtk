(** Who owns a value, and which converter follows from it.

    A record reaches OCaml as a custom block holding a C pointer, or, when it is
    a value record, as an OCaml record holding its fields. Three converters
    build one, and picking the wrong one is a double free or a leak:

    - [<c_type>_copy_to_ml] copies what a borrowed pointer refers to: a
      [transfer none] value, a struct on the C stack, or an element inside a C
      array.
    - [<c_type>_adopt_to_ml] takes over a pointer the caller already owns.
    - [<c_type>_static_to_ml] wraps a pointer C owns for the life of the
      program; OCaml never frees it.

    In the other direction [<c_type>_val] lends the pointer to a C call, and
    [<c_type>_copy_from_ml] makes a copy for a C function that consumes its
    argument. For a value record both fill a new C struct from the fields.

    A value record whose struct points to other memory has only
    [<c_type>_copy_to_ml], and [<c_type>_from_ml] with [<c_type>_clear], which
    frees what the former allocated. GLib has no function to free such a struct,
    so one that changes hands is not supported. *)

val layout :
  ctx:Types.generation_context -> Types.gir_record -> Types.record_layout

val is_plain_data : ctx:Types.generation_context -> Types.gir_record -> bool
(** [is_plain_data ~ctx record] is [true] when the struct's fields are all
    numbers, enumerations, or fixed arrays and nested structs of the same, so a
    byte copy shares nothing with the original. A record whose fields are not
    described, or have a type this cannot resolve, is not plain data. *)

val is_value_record : ctx:Types.generation_context -> Types.gir_record -> bool
(** [is_value_record ~ctx record] is [true] for plain data whose fields are all
    public. It is an immutable OCaml record instead of a C pointer. A struct
    with private fields can't be, because its fields say nothing about what they
    hold.

    When the struct has no registered type, its fields can also be pointers, of
    the kinds in {!pointer}. A registered type has its own way to copy what it
    points to, so it stays a C pointer. *)

val is_plain_type : ctx:Types.generation_context -> Types.gir_type -> bool
(** Whether a field of this type is plain data, held in the struct itself. *)

type pointer =
  | String
  | String_array  (** Ends with [NULL]. *)
  | Reference  (** To a GObject or a boxed record. *)

val pointer_field :
  ctx:Types.generation_context -> Types.gir_type -> pointer option
(** What a value record's field points to. [None] when it isn't a pointer, or is
    one that can't be converted, such as a [gpointer]. *)

val is_reference : ctx:Types.generation_context -> Types.gir_type -> bool
(** Whether the type is a pointer to a GObject or a boxed record. *)

val strategy :
  get_type_func:string option -> Types.record_layout -> Types.transfer_strategy

val strategy_of_record :
  ctx:Types.generation_context -> Types.gir_record -> Types.transfer_strategy

val is_value : Types.transfer_strategy -> bool
(** Whether the type is a value record. *)

val clear : string -> string
(** The function that frees what [fill_from_ml] allocated. *)

val needs_clearing : Types.type_mapping -> bool
(** Whether a struct filled in from the value record has to be cleared. There is
    no [<c_type>_val] for these. *)

val can_copy : Types.transfer_strategy -> bool
(** Whether the record has [_copy_to_ml] and [_copy_from_ml] converters. *)

val copy_expr : get_type_func:string option -> c_type:string -> string -> string
(** [copy_expr ~get_type_func ~c_type pointer] is the C expression for a heap
    copy of a record that {!can_copy}. *)

val adopt_to_ml : string -> string
(** [adopt_to_ml c_type] is the name of the converter. Likewise the others. *)

val copy_to_ml : string -> string
val static_to_ml : string -> string
val copy_from_ml : string -> string

val fill_from_ml : string -> string
(** The function that fills a C struct from a value record. *)

val borrowed_to_ml : c_type:string -> Types.transfer_strategy -> string
(** The converter for a borrowed record pointer. *)

val is_owned : Types.transfer_ownership -> bool
(** Whether a scalar value with this annotation belongs to the receiver. *)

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
    a record or a new reference to an object, because the OCaml value still owns
    the original and its finalizer will free it. *)

val ref_from_ml : string
(** The C function that converts an object argument and adds a reference for the
    C function being called to own. *)
