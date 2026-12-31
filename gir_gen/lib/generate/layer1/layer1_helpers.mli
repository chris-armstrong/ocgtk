type output_mode = Interface | Implementation

val detect_class_hierarchy_names :
  ctx:'a ->
  class_name:string ->
  parent_chain:string list ->
  unit ->
  string * string

val base_type :
  ctx:Types.generation_context ->
  entity_kind:Filtering.entity_kind ->
  class_name:string ->
  parent_chain:string list ->
  string
(** The definition of the module's [t]:
    ["[`button | `widget | ...] Gobject.obj"] for a class or interface, tagged
    with its ancestors, and ["[ `gdk_rgb_a ] Gobject.record"] for a record. *)

val print_indent : string -> Buffer.t -> unit

val combine_return_and_out_types : string -> string list -> string
(** The type of a function that returns the first type and has out parameters of
    the others; a ["unit"] return is left out when there are any. *)

val result_type : ?optional:bool -> throws:bool -> string -> string
(** The type of what a function returns: in an [option] when [optional], and in
    a [result] when it throws. *)

val method_param_types : Types.gir_method -> string list -> string list
(** The parameter types of a method's function: [t] first, unless the function
    makes the record. *)

val method_result_type :
  Types.gir_method -> return_type:string -> out_types:string list -> string
(** The type of what a method's function returns, with the record that the C
    function changed or filled in. *)

val method_handles_property :
  StdLabels.String.t -> Types.gir_method list -> bool

val map_gir_type_to_ocaml :
  ctx:Types.generation_context ->
  class_name:string ->
  gir_type:Types.gir_type ->
  is_nullable:bool ->
  string

val map_constructor_param :
  ctx:Types.generation_context -> class_name:string -> Types.gir_param -> string

val convert_method_param_to_ocaml_type :
  ctx:Types.generation_context ->
  class_name:string ->
  Types.gir_param ->
  string option

val convert_out_param_to_ocaml_type :
  ctx:Types.generation_context ->
  class_name:string ->
  Types.gir_param ->
  string option

val format_external :
  ocaml_name:string ->
  signature:string ->
  ml_name:string ->
  param_count:int ->
  string

val documented_external :
  doc:Doc_emit.t option ->
  ocaml_name:string ->
  signature:string ->
  ml_name:string ->
  param_count:int ->
  string
(** {!format_external} with the comment for ocamldoc. *)

val property_naming :
  prop:Types.gir_property -> type_mapping:Types.type_mapping -> string * string
