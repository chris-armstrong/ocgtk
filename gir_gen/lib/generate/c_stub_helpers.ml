(* C Stub Code Generation - Shared Helpers *)

(** This module provides organized C stub code generation functionality. The
    following sub-modules have been extracted to separate files for better
    organization:
    - Type_analysis: Type classification and property introspection
      (c_stub_type_analysis.ml)
    - Array_conv: Array conversion between OCaml and C (c_stub_array_conv.ml)
    - GValue: GValue getter/setter generation (c_stub_gvalue.ml)

    This module re-exports these modules for backward compatibility and
    provides:
    - Code_gen: Code generation utilities (headers, return statements, etc.)
    - Forward_decl: Forward declaration generation helpers *)

open Gen_buffer
open Containers
open StdLabels
open Types

(* Get C include header for a namespace. This uses
   hardcoded values for now because the c:include is
   not properly parsed from the GIR file. *)
let include_header_for_namespace namespace_name =
  let ns_lower = String.lowercase_ascii namespace_name in
  match ns_lower with
  | "gtk" -> "#include <gtk/gtk.h>"
  | "gdk" -> "#include <gtk/gtk.h>"
  | "pango" -> "#include <pango/pango.h>"
  | "gdkpixbuf" -> "#include <gdk-pixbuf/gdk-pixbuf.h>"
  | "gsk" -> "#include <gtk/gtk.h>"
  | "graphene" -> "#include <graphene.h>"
  | "gio" -> "#include <gio/gio.h>"
  | "gobject" -> "#include <glib-object.h>"
  | "cairo" -> "#include <cairo-gobject.h>"
  | "pangocairo" -> "#include <pango/pangocairo.h>"
  | _ -> Fmt.str "#include <%s/%s.h>" ns_lower ns_lower

(* [get_c_type_str ~ctx gir_type] retrieves the C type string representation for a
   GIR type. Returns the c_type directly if present, otherwise consults the
   type mapping context. Falls back to "void" if no mapping is found. Shared
   by the method and property C-stub generators. *)
let get_c_type_str ~ctx (gir_type : gir_type) =
  match gir_type.c_type with
  | Some c_type -> c_type
  | None ->
      Type_mappings.find_type_mapping_for_gir_type ~ctx gir_type
      |> Option.map (fun (tm : type_mapping) -> tm.c_type)
      |> Option.value ~default:"void"

(** Code generation utilities *)
module Code_gen = struct
  (* Default type mapping for when no mapping is found *)
  let default_type_mapping =
    {
      ocaml_type = "unit";
      c_to_ml = "Val_unit";
      ml_to_c = "Unit_val";
      layer2_class = None;
      c_type = "void";
      is_value_type_record = false;
      transfer_strategy = Ts_none;
    }

  (* Generate C file header with common includes and type conversions *)
  let generate_c_file_header ~ctx ?(class_name = "") () =
    let buf = Buffer.create 1024 in
    Buffer.add_string buf "/* GENERATED CODE - DO NOT EDIT */\n";
    if not (String.equal class_name "") then
      bprintf buf "/* C bindings for %s */\n" class_name
    else
      bprintf buf "/* Generated from %s.gir */\n" ctx.namespace.namespace_name;
    Buffer.add_string buf "\n";
    bprintf buf "%s\n"
      (include_header_for_namespace ctx.namespace.namespace_name);
    Buffer.add_string buf "#include <caml/mlvalues.h>\n";
    Buffer.add_string buf "#include <caml/memory.h>\n";
    Buffer.add_string buf "#include <caml/alloc.h>\n";
    Buffer.add_string buf "#include <caml/callback.h>\n";
    Buffer.add_string buf "#include <caml/fail.h>\n";
    Buffer.add_string buf "#include <caml/hash.h>\n";
    Buffer.add_string buf "#include <caml/custom.h>\n";
    Buffer.add_string buf "#include \"wrappers.h\"\n";
    (* Include converters.h for GTK library - contains GTK/GDK/Pango specific type conversions *)
    if String.equal (String.lowercase_ascii ctx.namespace.namespace_name) "gtk"
    then Buffer.add_string buf "#include \"converters.h\"\n";
    Buffer.add_string buf "\n";
    (* Linux-only GIO headers are guarded so the stub file compiles on macOS/FreeBSD. *)
    let is_linux_only_header h =
      let starts_with prefix s =
        let n = String.length prefix in
        String.length s >= n && String.equal (String.sub s ~pos:0 ~len:n) prefix
      in
      starts_with "gio/gunix" h
      || String.equal h "gio/gdesktopappinfo.h"
      || String.equal h "gio/gfiledescriptorbased.h"
    in
    let regular_includes, linux_only_includes =
      List.partition
        ~f:(fun h -> not (is_linux_only_header h))
        ctx.repository.repository_c_includes
    in
    List.iter
      ~f:(fun c_include ->
        Buffer.add_string buf (Fmt.str "#include <%s>\n" c_include))
      regular_includes;
    (match linux_only_includes with
    | [] -> ()
    | _ ->
        Buffer.add_string buf "#ifdef __linux__\n";
        List.iter
          ~f:(fun c_include ->
            Buffer.add_string buf (Fmt.str "#include <%s>\n" c_include))
          linux_only_includes;
        Buffer.add_string buf "#endif /* __linux__ */\n");

    (* Include library-specific header for type conversions and forward declarations *)
    Buffer.add_string buf
      "/* Include library-specific type conversions and forward declarations */\n";
    let ns_lower = String.lowercase_ascii ctx.namespace.namespace_name in
    bprintf buf "#include \"%s_decls.h\"\n" ns_lower;
    Buffer.add_string buf "\n";

    (* Type-specific macros are defined in the library-specific <ns>_decls.h header
       which is included above. No need to generate them here. *)
    Buffer.contents buf

  (* Helper: extract base C type by removing trailing pointer *)
  let base_c_type_of c_type =
    CCString.chop_suffix ~suf:"*" c_type |> Option.value ~default:c_type

  (** The C statements that set [ret] to a result, or to a tuple of several. *)
  let store_results = function
    | [ single ] -> [ Fmt.str "ret = %s;" single ]
    | results ->
        Fmt.str "ret = caml_alloc(%d, 0);" (List.length results)
        :: List.mapi results ~f:(fun i expr ->
            Fmt.str "Store_field(ret, %d, %s);" i expr)

  (** Build return statement code based on return type and out parameters.
      Handles both throwing and non-throwing methods. *)
  let build_return_statement ~throws ml_primary out_conversions =
    match (ml_primary, out_conversions) with
    | None, [] ->
        if throws then
          "if (error == NULL) CAMLreturn(Res_Ok(ValUnit)); else \
           CAMLreturn(Res_Error(Val_GError(error)));"
        else "CAMLreturn(Val_unit);"
    | Some v, [] ->
        if throws then
          Fmt.str
            "if (error == NULL) CAMLreturn(Res_Ok(%s)); else \
             CAMLreturn(Res_Error(Val_GError(error)));"
            v
        else Fmt.str "CAMLreturn(%s);" v
    | None, [ single ] ->
        if throws then
          "CAMLlocal1(ret);\n    ret = " ^ single
          ^ ";\n\
            \    if (error == NULL) CAMLreturn(Res_Ok(ret)); else \
             CAMLreturn(Res_Error(Val_GError(error)));"
        else Fmt.str "CAMLreturn(%s);" single
    | _, outs ->
        let return =
          if throws then
            "if (error == NULL) CAMLreturn(Res_Ok(ret)); else \
             CAMLreturn(Res_Error(Val_GError(error)));"
          else "CAMLreturn(ret);"
        in
        String.concat ~sep:"\n    "
          ("CAMLlocal1(ret);"
           :: store_results (Option.to_list ml_primary @ outs)
          @ [ return ])

  (** Generate C code for constructors by iterating and filtering. Applies
      [Filtering.should_generate_constructor] filter and appends generated code
      to the buffer. *)
  let generate_constructors ~ctx ~c_type ~class_name ~buf ~generator
      constructors =
    List.iter
      ~f:(fun ctor ->
        if Filtering.should_generate_constructor ~ctx ctor then
          try Buffer.add_string buf (generator ~ctx ~c_type ~class_name ctor)
          with Failure msg ->
            Fmt.epr "  Warning: skipping constructor %s: %s\n" ctor.ctor_name
              msg)
      constructors

  (** Generate C code for methods by iterating and filtering. Applies the
      central [Filtering.should_skip_method_binding], passing [entity_kind] so
      the record copy/free/unref filter is folded into the same answer as
      varargs / unsupported arrays / non-introspectable etc. Methods are
      processed in reverse order (List.rev). *)
  let generate_methods ~ctx ~c_type ~class_name ~buf ~generator ~entity_kind
      methods =
    List.iter
      ~f:(fun (meth : gir_method) ->
        if not (Filtering.should_skip_method_binding ~ctx ~entity_kind meth)
        then
          try Buffer.add_string buf (generator ~ctx ~c_type meth class_name)
          with Failure msg ->
            Fmt.epr "  Warning: skipping method %s: %s\n" meth.method_name msg)
      (List.rev methods)
end

(** Forward declaration generation helpers - shared across record, class, enum,
    and bitfield modules *)
module Forward_decl = struct
  (** Generate a section of forward declarations. Common pattern across record,
      class, enum, and bitfield modules.

      Parameters:
      - buf: Buffer to append declarations to
      - items: List of items to generate declarations for
      - section_comment: Comment header for this section
      - generate_one: Function to generate declarations for a single item
      - deduplicate: Whether to track seen types with Hashtbl (default: true) *)
  let generate_section ~(buf : Buffer.t) ~(items : 'a list)
      ~(section_comment : string) ~(generate_one : 'a -> unit)
      ?(deduplicate : bool = true) () =
    if List.length items > 0 then (
      Buffer.add_string buf section_comment;
      let seen = if deduplicate then Some (Hashtbl.create 97) else None in
      List.iter
        ~f:(fun item ->
          match seen with
          | Some tbl when Hashtbl.mem tbl item -> ()
          | Some tbl ->
              Hashtbl.add tbl item ();
              generate_one item
          | None -> generate_one item)
        items;
      Buffer.add_string buf "\n")
end

(* Re-export commonly used functions at top level for backward compatibility *)
(* Type alias — shares the definition with Type_analysis, no conversion needed *)
type property_gvalue_info =
  C_stub_type_analysis.Type_analysis.property_gvalue_info

let analyze_property_type ~ctx (gir_type : Types.gir_type) =
  C_stub_type_analysis.Type_analysis.analyze_property_type ~ctx gir_type

let is_copy_method = Filtering.is_copy_method
let is_free_method = Filtering.is_free_method
let is_copy_or_free = Filtering.is_copy_or_free
let list_contains = C_stub_type_analysis.Type_analysis.list_contains
let is_string_type = Filtering.is_string_type
let generate_array_ml_to_c = C_stub_array_conv.Array_conv.generate_array_ml_to_c
let generate_array_c_to_ml = C_stub_array_conv.Array_conv.generate_array_c_to_ml
let is_string_array = Filtering.is_string_array

(* No conversion needed — property_gvalue_info is now a type alias *)
let generate_gvalue_getter_assignment ~ml_name ~prop ~c_type_name ~prop_info =
  C_stub_gvalue.GValue.generate_gvalue_getter_assignment ~ml_name ~prop
    ~c_type_name ~prop_info

(* Generate setter without the unused prop parameter *)
let generate_gvalue_setter_assignment ~ml_name ~prop_info =
  C_stub_gvalue.GValue.generate_gvalue_setter_assignment ~ml_name ~prop:()
    ~prop_info

let generate_c_file_header = Code_gen.generate_c_file_header
let base_c_type_of = Code_gen.base_c_type_of
let store_results = Code_gen.store_results
let build_return_statement = Code_gen.build_return_statement
let generate_constructors = Code_gen.generate_constructors
let generate_methods = Code_gen.generate_methods
let default_type_mapping = Code_gen.default_type_mapping

(* Usually the C type shows whether a value is a pointer, and so whether it can be
   NULL. Two kinds of type have to be recognised by their mapping instead. A value
   record is always passed by pointer, but the type of a property has no C type.
   An object is always a pointer, but its C type can be [gpointer], which has no
   [*]. *)
let may_be_null ~(mapping : type_mapping) gir_type =
  Record_ownership.is_value mapping.transfer_strategy
  || Gir_type_pred.is_pointer gir_type
  ||
  match mapping.transfer_strategy with
  | Ts_gobject -> true
  | Ts_none | Ts_value _ | Ts_value_pointers | Ts_boxed _ | Ts_plain_data
  | Ts_plain_pointers | Ts_c_owned | Ts_gvariant ->
      false

(* Nullable conversion expressions - these depend on Type_analysis.analyze_property_type *)
let nullable_c_to_ml_expr ~ctx ~var ~(gir_type : gir_type)
    ~(mapping : type_mapping) ?(direction : Types.gir_direction = In) () =
  (* Check both the type_mapping flag (works for cross-namespace) and
     analyze_property_type (works for current namespace records with full record
     info). *)
  let is_struct_record =
    mapping.is_value_type_record
    ||
    match analyze_property_type ~ctx gir_type with
    | { record_info = Some ({ opaque = false; _ }, _, _); _ } -> true
    | _ -> false
  in
  (* An out record is a struct on the C stack, so it is passed by address and
     copied. An inout record is already a pointer to one. *)
  let var_expr =
    match direction with
    | Out when is_struct_record -> Fmt.str "&%s" var
    | Out | InOut | In -> var
  in
  let owned =
    match direction with
    | In -> Record_ownership.is_owned gir_type.transfer_ownership
    | Out | InOut -> not is_struct_record
  in
  let is_string = is_string_type gir_type.c_type in
  (* OCaml gets a copy of a string. If C gave us its own, it has to be freed. *)
  let is_owned_string =
    is_string && Record_ownership.is_owned gir_type.transfer_ownership
  in
  let converter =
    if is_owned_string then "copy_string_g_free"
    else Record_ownership.c_to_ml_converter ~owned mapping
  in
  if not gir_type.nullable then Fmt.str "%s(%s)" converter var_expr
  else
    match gir_type with
    | _ when is_owned_string -> Fmt.str "copy_string_option_g_free(%s)" var_expr
    | _ when is_string -> Fmt.str "Val_option_string(%s)" var_expr
    | _ when may_be_null ~mapping gir_type ->
        Fmt.str "Val_option(%s, %s)" var_expr converter
    | _ -> Fmt.str "%s(%s)" converter var_expr

let ref_statement ~var ~transfer (mapping : type_mapping) =
  let call name = Fmt.str "\nif (%s) %s(%s);" var name var in
  match (mapping.transfer_strategy, transfer) with
  | Ts_gobject, (TransferNone | TransferFloating) -> call "ml_object_ref_sink"
  | Ts_gvariant, TransferNone -> call "g_variant_ref"
  | Ts_gobject, (TransferFull | TransferContainer)
  | Ts_gvariant, (TransferFull | TransferContainer | TransferFloating)
  | ( ( Ts_none | Ts_value _ | Ts_value_pointers | Ts_boxed _ | Ts_plain_data
      | Ts_plain_pointers | Ts_c_owned ),
      _ ) ->
      ""

let nullable_ml_to_c_expr ?consumed ~var ~(gir_type : gir_type)
    ~(mapping : type_mapping) () =
  let is_consumed =
    Option.get_lazy
      (fun () ->
        match gir_type.transfer_ownership with
        | TransferFull -> true
        | TransferNone | TransferContainer | TransferFloating -> false)
      consumed
  in
  let ml_to_c =
    Record_ownership.ml_to_c_converter ~consumed:is_consumed mapping
  in
  (* Handle LIST_INLINE marker - should not reach here, handled by caller *)
  if String.equal mapping.ml_to_c "LIST_INLINE" then
    failwith
      "nullable_ml_to_c_expr: LIST_INLINE should be handled by caller before \
       reaching here"
  else
    (* Check for string types with transfer-ownership="full" - need to copy to mutable buffer *)
    match gir_type.transfer_ownership with
    | TransferFull when is_string_type gir_type.c_type ->
        (* String with transfer-full: copy to mutable buffer before passing *)
        if not gir_type.nullable then Fmt.str "String_copy(%s)" var
        else Fmt.str "String_option_val(String_copy(%s))" var
    | TransferNone | TransferContainer | TransferFloating | TransferFull -> (
        if
          (* Normal case - no copy needed *)
          not gir_type.nullable
        then Fmt.str "%s(%s)" ml_to_c var
        else
          match gir_type with
          | { c_type; _ } when is_string_type c_type ->
              Fmt.str "String_option_val(%s)" var
          | _ when may_be_null ~mapping gir_type ->
              Fmt.str "Option_val(%s, %s, NULL)" var ml_to_c
          | _ -> Fmt.str "%s(%s)" ml_to_c var)

(* Re-export forward declaration helper *)
let generate_forward_decl_section = Forward_decl.generate_section

(* {1 Version Guard Support} *)

(* The C declarations of a stub's parameters *)
let declare_params = List.map ~f:(fun name -> "value " ^ name)

(** Build params and param_names for a constructor with [n] parameters. *)
let make_constructor_params param_count =
  let param_names =
    match param_count with
    | 0 -> [ "unit" ]
    | n -> List.init ~len:n ~f:(fun i -> Fmt.str "arg%d" (i + 1))
  in
  (declare_params param_names, param_names)

let make_method_params (meth : gir_method) =
  let param_names = Method_instance.c_param_names meth in
  (declare_params param_names, param_names)

(* [generate_multi_param_function ~ml_name ~params ~param_names body_code]
   generates both native and bytecode C wrapper variants for functions with >5 parameters.
   Shared by generate_c_constructor and generate_c_method to eliminate the
   byte-for-byte duplication that previously lived in both modules.
   Takes the function name, C parameter declarations, parameter names, and body code.
   Returns the combined native + bytecode function code as a string. *)
let generate_multi_param_function ~ml_name ~params ~param_names body_code =
  let first_five = List.filteri ~f:(fun i _ -> i < 5) param_names in
  let rest = List.filteri ~f:(fun i _ -> i >= 5) param_names in

  (* Split remaining params into chunks of at most 5 for CAMLxparam *)
  let rec chunk_params params =
    match params with
    | [] -> []
    | _ ->
        let chunk = List.filteri ~f:(fun i _ -> i < 5) params in
        let remaining = List.filteri ~f:(fun i _ -> i >= 5) params in
        chunk :: chunk_params remaining
  in
  let xparam_chunks = chunk_params rest in
  let xparam_lines =
    String.concat ~sep:"\n"
      (List.map
         ~f:(fun chunk ->
           Fmt.str "CAMLxparam%d(%s);" (List.length chunk)
             (String.concat ~sep:", " chunk))
         xparam_chunks)
  in

  let native_func =
    Fmt.str
      "\nCAMLexport CAMLprim value %s_native(%s)\n{\nCAMLparam5(%s);\n%s\n%s}\n"
      ml_name
      (String.concat ~sep:", " params)
      (String.concat ~sep:", " first_five)
      xparam_lines body_code
  in

  let bytecode_func =
    Fmt.str
      "\n\
       CAMLexport CAMLprim value %s_bytecode(value * argv, int argn)\n\
       {\n\
       return %s_native(%s);\n\
       }\n"
      ml_name ml_name
      (String.concat ~sep:", "
         (List.mapi ~f:(fun i _ -> Fmt.str "argv[%d]" i) param_names))
  in

  native_func ^ bytecode_func

(** Build a CAMLprim failwith stub. With more than five parameters the stub is a
    native and bytecode pair, because those are the names its OCaml external
    refers to. *)
let emit_failwith_stub ~ml_name ~param_names failwith_msg =
  let params = declare_params param_names in
  let body =
    String.concat ~sep:""
      (List.map ~f:(Fmt.str "(void)%s;\n") param_names
      @ [ Fmt.str "caml_failwith(\"%s\");\nreturn Val_unit;\n" failwith_msg ])
  in
  if List.length params > 5 then
    generate_multi_param_function ~ml_name ~params ~param_names body
  else
    Fmt.str "\nCAMLexport CAMLprim value %s(%s)\n{\nCAMLparam%d(%s);\n%s}\n"
      ml_name
      (String.concat ~sep:", " params)
      (List.length params)
      (String.concat ~sep:", " param_names)
      body

(** Get the display name for a namespace for use in failwith messages *)
let namespace_display_name namespace_name =
  match namespace_name with
  | "Gtk" -> "GTK"
  | "Gdk" -> "GTK"
  | "Gsk" -> "GTK"
  | "Pango" -> "Pango"
  | "PangoCairo" -> "Pango"
  | "GdkPixbuf" -> "GdkPixbuf"
  | "Gio" -> "GLib"
  | "Graphene" -> "Graphene"
  | "cairo" -> "Cairo"
  | other -> other

(** Format version string for failwith messages: "M.m" (omit micro if 0) *)
let format_version_for_message (version : Version_guard.version) =
  if version.micro = 0 then Fmt.str "%d.%d" version.major version.minor
  else Fmt.str "%d.%d.%d" version.major version.minor version.micro

(* A stub for a library older than [version], which has no [class_name] *)
let emit_version_fallback_stub ~ctx ~class_name ~version ~ml_name ~param_names =
  emit_failwith_stub ~ml_name ~param_names
    (Fmt.str "%s requires %s >= %s" class_name
       (namespace_display_name ctx.namespace.namespace_name)
       (format_version_for_message version))

type fixed_stub = {
  ml_name : string;
  params : string list;
  body : string Lazy.t;
}

let emit_fixed_stub ~buf { ml_name; params; body } =
  bprintf buf "\nCAMLprim value %s(%s)\n{\n  CAMLparam%d(%s);\n%s}\n" ml_name
    (declare_params params |> String.concat ~sep:", ")
    (List.length params)
    (String.concat ~sep:", " params)
    (Lazy.force body)

let emit_fixed_fallback_stub ~ctx ~buf ~class_name ~version
    { ml_name; params; body = _ } =
  emit_version_fallback_stub ~ctx ~class_name ~version ~ml_name
    ~param_names:params
  |> Buffer.add_string buf

(** Emit a class-level fallback stub for a constructor. The stub accepts the
    same parameters and raises caml_failwith with the appropriate message. *)
let emit_fallback_constructor_stub ~ctx ~c_type:_ ~class_name ~ml_name
    ~c_identifier:_ ~version (ctor : gir_constructor) =
  let _params, param_names =
    make_constructor_params
      (List.length (Length_parameter.filtered_constructor_parameters ctor))
  in
  emit_version_fallback_stub ~ctx ~class_name ~version ~ml_name ~param_names

(** Emit a class-level fallback stub for a method. *)
let emit_fallback_method_stub ~ctx ~c_type:_ ~class_name ~ml_name
    ~c_identifier:_ ~version (meth : gir_method) =
  emit_version_fallback_stub ~ctx ~class_name ~version ~ml_name
    ~param_names:(Method_instance.c_param_names meth)

(** Emit a class-level fallback stub for a property getter. *)
let emit_fallback_property_getter_stub ~ctx ~c_type:_ ~class_name ~ml_name
    ~version (_prop : gir_property) =
  emit_version_fallback_stub ~ctx ~class_name ~version ~ml_name
    ~param_names:[ "self" ]

(** Emit a class-level fallback stub for a property setter. *)
let emit_fallback_property_setter_stub ~ctx ~c_type:_ ~class_name ~ml_name
    ~version (_prop : gir_property) =
  emit_version_fallback_stub ~ctx ~class_name ~version ~ml_name
    ~param_names:[ "self"; "arg1" ]

(** Emit a class-level fallback stub for the [get_type] wrapper. *)
let emit_fallback_get_type_stub ~ctx ~class_name ~ml_name ~version =
  emit_version_fallback_stub ~ctx ~class_name ~version ~ml_name
    ~param_names:[ "unit" ]

(* {1 OS Guard Support} *)

(** Map a single OS platform name to its C defined() expression. *)
let os_name_to_c_expr = function
  | "linux" -> "defined(__linux__)"
  | "macos" -> "(defined(__APPLE__) && defined(__MACH__))"
  | "freebsd" -> "defined(__FreeBSD__)"
  | "unix" -> "defined(G_OS_UNIX)"
  | "windows" -> "defined(_WIN32)"
  | os -> Fmt.str "defined(OS_%s)" (String.uppercase_ascii os)

(** Map an [Os_filter.t] to the opening C preprocessor guard line. *)
let os_to_c_guard_open = function
  | Os_filter.Os_only names ->
      let parts = List.map ~f:os_name_to_c_expr names in
      Fmt.str "#if %s" (String.concat ~sep:" || " parts)
  | Os_filter.Os_except names ->
      let parts =
        List.map ~f:(fun n -> Fmt.str "!(%s)" (os_name_to_c_expr n)) names
      in
      Fmt.str "#if %s" (String.concat ~sep:" && " parts)

(** Map an [Os_filter.t] to the closing C preprocessor guard line. *)
let os_to_c_guard_close = function
  | Os_filter.Os_only names ->
      Fmt.str "#endif /* %s */" (String.concat ~sep:" || " names)
  | Os_filter.Os_except names ->
      Fmt.str "#endif /* not %s */" (String.concat ~sep:", " names)

(** Human-readable display name for an [Os_filter.t] (used in failwith
    messages). *)
let os_display_name = function
  | Os_filter.Os_only [ "linux" ] -> "Linux"
  | Os_filter.Os_only [ "macos" ] -> "macOS"
  | Os_filter.Os_only [ "freebsd" ] -> "FreeBSD"
  | Os_filter.Os_only [ "unix" ] -> "Unix"
  | Os_filter.Os_only [ "windows" ] -> "Windows"
  | Os_filter.Os_only names -> String.concat ~sep:" or " names
  | Os_filter.Os_except names ->
      Fmt.str "non-%s" (String.concat ~sep:"/non-" names)

(** Wrap a generated stub in an OS guard. [os]: OS filter, or [None] to emit
    stub as-is. [failwith_stub]: string placed in the [#else] branch. [stub]:
    the actual implementation placed in the [#if] branch. *)
let emit_with_os_guard ~os ~failwith_stub ~stub buf =
  match os with
  | None -> Buffer.add_string buf stub
  | Some os_filter ->
      Buffer.add_char buf '\n';
      Buffer.add_string buf (os_to_c_guard_open os_filter);
      Buffer.add_char buf '\n';
      Buffer.add_string buf stub;
      Buffer.add_char buf '\n';
      Buffer.add_string buf "#else\n";
      Buffer.add_string buf failwith_stub;
      Buffer.add_char buf '\n';
      Buffer.add_string buf (os_to_c_guard_close os_filter);
      Buffer.add_char buf '\n'

(* A stub for the [#else] branch of an OS guard *)
let emit_os_fallback_stub ~class_name ~os ~ml_name ~param_names =
  emit_failwith_stub ~ml_name ~param_names
    (Fmt.str "%s is only available on %s" class_name (os_display_name os))

(** Emit an OS-fallback constructor stub that raises [caml_failwith]. *)
let emit_os_fallback_constructor_stub ~ctx:_ ~c_type:_ ~class_name ~ml_name
    ~c_identifier:_ ~os (ctor : gir_constructor) =
  let _params, param_names =
    make_constructor_params
      (List.length (Length_parameter.filtered_constructor_parameters ctor))
  in
  emit_os_fallback_stub ~class_name ~os ~ml_name ~param_names

(** Emit an OS-fallback method stub that raises [caml_failwith]. *)
let emit_os_fallback_method_stub ~ctx:_ ~c_type:_ ~class_name ~ml_name
    ~c_identifier:_ ~os (meth : gir_method) =
  emit_os_fallback_stub ~class_name ~os ~ml_name
    ~param_names:(Method_instance.c_param_names meth)

(** Emit an OS-fallback property getter stub that raises [caml_failwith]. *)
let emit_os_fallback_property_getter_stub ~ctx:_ ~c_type:_ ~class_name ~ml_name
    ~os (_prop : gir_property) =
  emit_os_fallback_stub ~class_name ~os ~ml_name ~param_names:[ "self" ]

(** Emit an OS-fallback property setter stub that raises [caml_failwith]. *)
let emit_os_fallback_property_setter_stub ~ctx:_ ~c_type:_ ~class_name ~ml_name
    ~os (_prop : gir_property) =
  emit_os_fallback_stub ~class_name ~os ~ml_name ~param_names:[ "self"; "arg1" ]

let emit_version_guard_open buf ~namespace version =
  Result.bind
    (Version_guard.parse_version version)
    (Version_guard.emit_c_guard namespace ~is_opening:true)
  |> Result.fold ~ok:(bprintf buf "%s\n") ~error:failwith

(** Wrap a generated stub in a member-level version guard when [resolve_guard]
    returns [Member_guard]. [fallback v] is called with the member version to
    produce the [#else] stub. Falls through to plain emit on parse errors or
    when no guard is needed (e.g. [No_guard] for same-version members). *)
let emit_with_member_guard ~ctx ?(version_namespace : string option = None)
    ~class_version ~member_version ~fallback ~stub buf =
  let guard_ns =
    match version_namespace with
    | Some ns -> ns
    | None -> ctx.namespace.namespace_name
  in
  match Version_guard.resolve_guard ~class_version ~member_version with
  | Ok (Version_guard.Member_guard v) -> (
      match Version_guard.emit_c_guard guard_ns v ~is_opening:true with
      | Ok guard_if -> (
          Buffer.add_char buf '\n';
          Buffer.add_string buf guard_if;
          Buffer.add_char buf '\n';
          Buffer.add_string buf stub;
          Buffer.add_char buf '\n';
          Buffer.add_string buf Version_guard.c_guard_else;
          Buffer.add_char buf '\n';
          Buffer.add_string buf (fallback v);
          match Version_guard.emit_c_guard guard_ns v ~is_opening:false with
          | Ok guard_endif -> Buffer.add_string buf (guard_endif ^ "\n")
          | Error _ -> Buffer.add_string buf "#endif\n")
      | Error _ -> Buffer.add_string buf stub)
  | _ -> Buffer.add_string buf stub
