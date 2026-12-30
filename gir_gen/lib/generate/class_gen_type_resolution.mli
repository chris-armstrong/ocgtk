module StringSet = Common.StringSet

type module_names = Class_gen_helpers.module_names = {
  layer1 : string;
  layer2 : string;
}

val sanitize_name : string -> string

val require_type :
  location:string -> gir_type_name:string -> string option -> string

val get_module_names : ctx:Types.generation_context -> string -> module_names
val is_same_cluster_class : same_cluster_classes:'a list -> 'a -> bool
val structural_type_for_class : ctx:'a -> string -> string
val ocaml_method_name : class_name:'a -> c_type:'b -> Types.gir_method -> string
val has_type_variable : string -> bool
val gir_type_of_name : string -> Types.gir_type

val resolve_parent_gir_type :
  same_cluster_classes:StdLabels.String.t list ->
  parent_name:StdLabels.String.t option ->
  Types.gir_type option

val should_skip_method :
  ctx:Types.generation_context ->
  entity_kind:Filtering.entity_kind ->
  Types.gir_method ->
  bool

val qualify_layer2_class_type :
  current_layer2_module:StdLabels.String.t -> Types.ocaml_class -> string

val qualify_layer2_class_name :
  current_layer2_module:StdLabels.String.t -> Types.ocaml_class -> string

val find_layer2_class_for_type :
  ctx:Types.generation_context -> Types.gir_type -> Types.ocaml_class option

val resolve_layer2_class_ref :
  ctx:Types.generation_context ->
  current_layer2_module:StdLabels.String.t ->
  gir_type:Types.gir_type ->
  string option

val resolve_layer2_class_name :
  ctx:Types.generation_context ->
  current_layer2_module:StdLabels.String.t ->
  gir_type:Types.gir_type ->
  string option

(** {1 Values that hold objects} *)

type object_value
(** A parameter or result that is an object, or a list or array of objects. *)

val object_value :
  ctx:Types.generation_context ->
  current_layer2_module:string ->
  nullable:bool ->
  Types.gir_type ->
  object_value option
(** [None] when the type mentions no class or interface with a layer 2 class. *)

val class_object_value :
  ctx:Types.generation_context ->
  current_layer2_module:string ->
  nullable:bool ->
  Types.gir_type ->
  object_value option
(** Like [object_value], but [None] for an array: the methods and constructors
    of a class pass arrays of objects as layer 1 values. *)

val object_type : object_value -> string
(** The value's layer 2 type, such as ["Widget.widget_t list option"]. *)

val to_layer1 : object_value -> string -> string
(** [to_layer1 value expr] is the expression converting the layer 2 [expr],
    which must be an identifier, to layer 1. *)

val to_layer2 : throws:bool -> object_value -> string -> string
(** [to_layer2 ~throws value expr] is the expression converting the layer 1
    [expr] to layer 2. With [throws], [expr] is a [result] of the value. *)

val resolve_ocaml_type :
  ctx:Types.generation_context ->
  current_layer2_module:StdLabels.String.t ->
  gir_type:Types.gir_type ->
  string option

val map_param_sig :
  ctx:Types.generation_context ->
  same_cluster_classes:'a ->
  current_layer2_module:StdLabels.String.t ->
  Types.gir_param ->
  string

val convert_to_partial_object_type :
  ctx:'a ->
  current_layer2_module:'b ->
  same_cluster_classes:'c ->
  param_info:'d ->
  'e ->
  'e
