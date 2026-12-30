(** The functions that read and change the fields of a record that is a C
    pointer. {!Record_fields} says which fields have them. *)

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
  has_make : bool;
      (** Only when the setters reach every field of the struct: one that they
          miss, such as the class of a [PangoAttribute], would be left [NULL].
      *)
}

val find : ctx:Types.generation_context -> c_type:string -> t
(** For the type of the current namespace with this C type. Nothing for one that
    is not such a record.

    @raise Failure as {!Value_record.fields} does. *)
