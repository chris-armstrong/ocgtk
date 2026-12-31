module Out_conv = C_stub_method_out

val ( let* ) : 'a option -> ('a -> 'b option) -> 'b option

module Log : Logs.LOG

val generate_ref_sink_stmt :
  transfer_ownership:Types.transfer_ownership -> Types.type_mapping -> string

val handle_void_return :
  c_name:string ->
  args:string ->
  out_array_conv_code:string ->
  out_conversions:string list ->
  out_array_cleanup_list:'a ->
  string * string * 'a

val handle_array_return :
  ctx:Types.generation_context ->
  meth:Types.gir_method ->
  c_name:string ->
  args:string ->
  out_array_conv_code:string ->
  ret_type:string ->
  out_conversions:string list ->
  out_array_cleanup_list:string list ->
  string * string * string list

val handle_scalar_return :
  ctx:Types.generation_context ->
  meth:Types.gir_method ->
  c_name:string ->
  args:string ->
  out_array_conv_code:string ->
  ret_type:string ->
  mapping:Types.type_mapping ->
  out_conversions:string list ->
  out_array_cleanup_list:'a ->
  string * string * 'a

val handle_list_return :
  ctx:Types.generation_context ->
  meth:Types.gir_method ->
  c_name:string ->
  args:string ->
  out_array_conv_code:string ->
  out_conversions:'a ->
  out_array_cleanup_list:'b ->
  string * string * 'b

val handle_non_void_return :
  ctx:Types.generation_context ->
  meth:Types.gir_method ->
  c_name:string ->
  args:string ->
  ret_type:string ->
  out_array_conv_code:string ->
  out_conversions:string list ->
  out_array_cleanup_list:string list ->
  string * string * string list

val build_return_conversion :
  ctx:Types.generation_context ->
  meth:Types.gir_method ->
  c_name:string ->
  args:string ->
  ret_type:string option ->
  out_array_conv_code:string ->
  out_conversions:string list ->
  out_array_cleanup_list:string list ->
  string * string * string list

val build_method_call :
  meth:Types.gir_method -> c_name:string -> c_args:string list -> string

val build_method_return :
  ctx:Types.generation_context ->
  meth:Types.gir_method ->
  c_name:string ->
  c_args:string list ->
  instance_results:string list ->
  string * string * string list

val generate_c_method :
  ctx:Types.generation_context ->
  c_type:string ->
  Types.gir_method ->
  'a ->
  string
