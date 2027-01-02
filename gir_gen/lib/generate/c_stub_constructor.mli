module Log : Logs.LOG

val generate_constructor_error_decl : throws:bool -> string

val generate_constructor_return_stmt :
  throws:bool ->
  borrows_from:Types.borrow option ->
  check_null:(string -> string) ->
  val_macro:string ->
  var_name:string ->
  string

val build_constructor_call : string list -> bool -> string

val build_constructor_return :
  c_type:string ->
  class_name:'a ->
  Types.gir_constructor ->
  int ->
  string list ->
  string list ->
  string ->
  string ->
  string ->
  string ->
  array_decls:string ->
  cleanup_code:string list ->
  check_null:(string -> string) ->
  string

val generate_c_constructor :
  ctx:Types.generation_context ->
  c_type:string ->
  class_name:'a ->
  Types.gir_constructor ->
  string
