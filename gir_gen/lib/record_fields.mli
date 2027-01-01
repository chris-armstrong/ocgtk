(** Decides which fields of a C struct the generated OCaml code can read and
    change.

    {!Record_accessors} asks {!accessible} for the fields of a record before the
    generators write any code. The namespace loader and the dependency analysis
    use the same list.

    It covers records that are a C pointer in OCaml. A getter copies the field's
    value out of the struct. That is safe for a number, but what a pointer leads
    to has to be there for as long as the OCaml value is. Some copy functions
    duplicate it and some only copy the pointer, as [PangoGlyphItemIter]'s does,
    and the GIR doesn't say which. Nor does it say what a reference counted
    record keeps alive. So the pointer fields of a record have accessors only
    when its override says [(ownership deep)], after someone has read the C
    code.

    A deep copy can have setters. They change OCaml's own copy, so a reference
    counted record has none: it is shared with everyone who holds a reference.

    Records that are OCaml records have no accessors: see {!Value_record}. *)

type content =
  | Same_as_value_record  (** One of the kinds that a value record can hold. *)
  | Reference_array of Types.gir_type
      (** A [NULL]-terminated array of pointers to GObjects or boxed records,
          with the type of an element. *)
  | Counted_array of { length : string; element_type : Types.gir_type }
      (** The struct's field [length] holds the number of elements. *)

type t = { gir : Types.gir_record_field; content : content; settable : bool }

val is_boxed_pointer : ctx:Types.generation_context -> Types.gir_record -> bool
(** Whether the record has a registered type and is not a value record. *)

val is_ref_counted : Types.gir_record -> bool

val passing :
  ctx:Types.generation_context -> Types.gir_record -> [ `Copied | `Lent ] option
(** Whether a signal handler is given the original record or a copy of it.

    - [`Lent]: the original. The handler may only use it until it returns. We do
      this when the GIR file lists the record's fields, as it does for
      [GtkTextIter]. GTK often lets handlers change such a record, and reads the
      changes afterwards. Changes to a copy would be lost.
    - [`Copied]: a copy, which the handler can keep. We do this when the GIR
      file doesn't list the fields, as for [GtkTreePath]. Handlers don't change
      these records.
    - [None]: neither. Some records become plain OCaml records, which are
      handled elsewhere. Others have no [copy] method in the GIR file, so we
      don't know that they can be copied safely. *)

val is_mutable : ctx:Types.generation_context -> Types.gir_record -> bool
(** Whether the record's fields can have setters. *)

val accessible : ctx:Types.generation_context -> Types.gir_record -> t list
(** In declaration order. Leaves out private fields, reference counts, array
    lengths (the OCaml array has its own), and types that can't be converted. *)

val converted :
  ctx:Types.generation_context ->
  Types.gir_record ->
  Types.gir_record_field list
(** The fields that have a value in OCaml: all of a value record's, or the
    {!accessible} ones. *)
