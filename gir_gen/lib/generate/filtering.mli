(* Shared filtering helpers for GIR generators *)

open Types

(* Check if a type is simple (has known mapping) *)
val has_simple_type : ctx:generation_context -> gir_type -> bool

(* Check if a type is an array type *)
val is_array_type : gir_type -> bool

(* Check if a property should be generated *)
val should_generate_property :
  ctx:generation_context ->
  class_name:'a ->
  methods:gir_method list ->
  gir_property ->
  bool

(* Discriminator for the entity flavour a method belongs to. Threaded as a
   non-optional argument through every method-emission entry point so the
   record-specific copy/free/unref filter can be folded into one predicate
   instead of multiple ad-hoc list-level pre-filters. *)
type entity_kind = Class | Interface | Record

(* Convenience: project a Types.entity to its kind. *)
val entity_kind_of_entity : entity -> entity_kind

(* Returns true if OCaml programs shouldn't get this method. [entity_kind] says
   whether the method belongs to a class, an interface or a record.

   Methods named [ref] and [unref] are always skipped. C programs call them to
   say when they start and stop using an object, but in OCaml the garbage
   collector does that.

   For a record, methods that copy or free it are skipped too. The garbage
   collector frees the record, so a program that also freed it would free the
   same memory twice. *)
val should_skip_method_binding :
  ctx:generation_context -> entity_kind:entity_kind -> gir_method -> bool

(* True if the method's name or c-identifier looks like a record copy
   constructor (e.g. [gtk_tree_path_copy], [pango_attribute_copy]). *)
val is_copy_method : gir_method -> bool

(* True if the method's name or c-identifier looks like a record destructor
   (matches [free], [unref] and [destroy], bare or as a suffix). *)
val is_free_method : gir_method -> bool

(* True if the method is a record copy or destructor. Equivalent to
   [is_copy_method m || is_free_method m]. *)
val is_copy_or_free : gir_method -> bool

(* Check if a constructor has varargs *)
val constructor_has_varargs : gir_constructor -> bool

(* Check if a constructor should be generated *)
val should_generate_constructor :
  ctx:generation_context -> gir_constructor -> bool

(* Check if a record should be generated. For example, private records are excluded from generation *)
val should_generate_record : gir_record -> bool
val should_generate_class : gir_class -> bool
val should_generate_interface : gir_interface -> bool

(* Check if a C type is a string type *)
val is_string_type : string option -> bool

(* Check if an array contains string elements *)
val is_string_array : gir_array -> bool

(* Check if an array type lacks length information for C code generation *)
val array_lacks_length_info : gir_array -> bool

(* Check if a standalone function should be generated *)
val should_generate_function : gir_function -> bool
