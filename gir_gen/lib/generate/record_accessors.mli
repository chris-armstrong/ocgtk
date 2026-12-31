(** Chooses the names of the OCaml functions that read and change the fields of
    a C struct.

    The generators of the C stubs and of the OCaml modules call {!find}, so that
    both declare the same functions.

    A function that would have the name of one of the record's methods or
    constructors is left out. {!Record_fields} decides which fields are
    considered at all. *)

type accessor = {
  field : Value_record.field;
  getter : string option;
  setter : string option;
}
(** The OCaml names. [None] when the record has a method or constructor with the
    same name, or when the field has no setter. *)

type t = {
  accessors : accessor list;
  has_update : bool;
  has_copy : bool;
      (** For a record that OCaml code can change, or that a signal handler can
          only use until it returns. *)
  has_make : bool;
      (** Only when the setters reach every field of the struct: one that they
          miss, such as the class of a [PangoAttribute], would be left [NULL].
      *)
}

val find : ctx:Types.generation_context -> c_type:string -> t
(** For the type of the current namespace with this C type. Nothing for one that
    is not such a record.

    @raise Failure as {!Value_record.fields} does. *)
