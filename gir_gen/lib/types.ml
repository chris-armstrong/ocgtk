(* Type Definitions for GIR Code Generator *)

open Sexplib.Std

type transfer_ownership =
  | TransferNone
  | TransferFull
  | TransferContainer
  | TransferFloating

type gir_array = {
  length : int option;
      (* Parameter index containing array length, if applicable *)
  zero_terminated : bool; (* Whether the array is null/zero-terminated *)
  fixed_size : int option; (* Fixed size of array, if known at compile time *)
  element_type : gir_type; (* Type of array elements *)
  array_name : string option;
      (* Array type name (e.g., "GLib.PtrArray" for GPtrArray) *)
  elements_per_length : int;
      (** How many elements the length parameter counts as one. 1, unless the
          override file says otherwise. *)
}

and gir_type = {
  name : string;
  c_type : string option;
  nullable : bool;
  transfer_ownership : transfer_ownership;
  array : gir_array option; (* Present if this type represents an array *)
}

type gir_direction = In | Out | InOut

type gir_deprecation = {
  deprecated : bool;
  deprecated_version : string option;
  deprecated_doc : string option; (* <doc-deprecated> prose *)
}

type string_length_unit = Bytes | Characters [@@deriving sexp, eq]

type string_length = { string_index : int; length_unit : string_length_unit }
(** The string parameter at [string_index], and what its length counts. *)

type gir_param = {
  param_name : string;
  param_type : gir_type;
  direction : gir_direction;
  nullable : bool;
  varargs : bool;
  caller_allocates : bool;
      (* True if caller allocates the buffer for out params *)
  length_of : string_length option;
      (** From the override file: the parameter is the length of a string. *)
  param_doc : string option; (* <doc> child of the <parameter> element *)
}

type borrow_source = Self | Parameter of string [@@deriving sexp, eq]

type borrow = {
  source : borrow_source;
      (** What the result points into: the value the method is called on, or an
          argument. *)
  copied : bool;
      (** The result needs a copy of its own, because the source can change or
          move. *)
}
[@@deriving sexp, eq]

(** What a method does with the record it is called on. *)
type instance_role =
  | Instance_in  (** Reads it. *)
  | Instance_updated
      (** Changes it in place. A plain data record is immutable in OCaml, so the
          function returns the new value. *)
  | Instance_filled
      (** Overwrites all of it, so the function takes no record and returns the
          new one. With a [gboolean] result it returns an [option]. *)

type gir_method = {
  method_name : string;
  c_identifier : string;
  return_type : gir_type;
  instance_transfer : transfer_ownership;
      (* transfer-ownership of the <instance-parameter>: [TransferFull] when
         the C function consumes the instance it is called on *)
  instance_is_const : bool;
      (* Whether the instance parameter's C type is a pointer to const *)
  instance_role : instance_role;
      (* [Instance_in] until [Method_instance] works it out from the record *)
  borrows_from : borrow option;
      (** From the override file: the result points into another value. *)
  requires : string option;
      (** From the override file: a pointer field of the record that the
          function follows without checking it for [NULL]. *)
  parameters : gir_param list;
  doc : string option;
  return_doc : string option; (* <doc> child of the <return-value> element *)
  throws : bool;
  get_property : string option;
  set_property : string option;
  introspectable : bool;
  version : string option;
  version_namespace : string option;
  os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_function = {
  function_name : string;
  c_identifier : string;
  return_type : gir_type;
  parameters : gir_param list;
  doc : string option;
  return_doc : string option; (* <doc> child of the <return-value> element *)
  throws : bool;
  introspectable : bool;
  version : string option;
  version_namespace : string option;
  os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type signal_run_when = RunFirst | RunLast | RunCleanup

type gir_signal = {
  signal_name : string;
  return_type : gir_type;
  sig_parameters : gir_param list;
  doc : string option;
  return_doc : string option; (* <doc> child of the <return-value> element *)
  version : string option;
  version_namespace : string option;
  os : Os_filter.t option;
  run_when : signal_run_when option;
  action : bool;
  no_recurse : bool;
  no_hooks : bool;
  deprecation : gir_deprecation option;
}

type gir_constructor = {
  ctor_name : string;
  c_identifier : string;
  ctor_parameters : gir_param list;
  ctor_transfer : transfer_ownership;
      (** Whether the caller owns the reference to the new object. If this is
          [TransferNone], the stub has to add one. A constructor that returns a
          floating reference is also [TransferNone]. *)
  borrows_from : borrow option;
      (** From the override file: the result points into another value. *)
  ctor_doc : string option;
  throws : bool;
  ctor_introspectable : bool;
  version : string option;
  version_namespace : string option;
  os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_property = {
  prop_name : string;
  prop_type : gir_type;
  readable : bool;
  writable : bool;
  construct_only : bool;
  prop_doc : string option;
  prop_default : string option;  (** GIR [default-value=], a C value. *)
  version : string option;
  version_namespace : string option;
  os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_record_field = {
  field_name : string;
  field_type : gir_type option;
  readable : bool;
  writable : bool;
  is_private : bool;
  field_bits : int option;  (** Width of a C bit-field. *)
  field_default : string option;
      (** From the override file: what [make] uses when the caller leaves the
          field out, and what the field reads as when the installed library
          lacks it. *)
  field_non_null : bool;
      (** From the override file: a pointer that C never sets to [NULL]. *)
  field_readonly : bool;
      (** From the override file: the field gets no setter, even when the record
          has them. *)
  field_length : string option;
      (** For an array, the field that holds its length. *)
  field_doc : string option;
  field_version : string option;
  field_version_namespace : string option;
  field_os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_record = {
  record_name : string;
  c_type : string;
  glib_type_name : string option;
  glib_get_type : string option;
  opaque : bool;
  disguised : bool;
  introspectable : bool;
  c_symbol_prefix : string option;
  is_gtype_struct_for : string option;
      (* glib:is-gtype-struct-for attribute - class structs to skip *)
  owns_pointers : bool;
      (** From the override file: whatever the fields point to stays valid for
          as long as a copy of the record or a reference to it. *)
  keeps_alive : string option;
      (** The method named by a [(keeps_alive ...)] override. It returns the
          object that the record points into. *)
  fields : gir_record_field list;
  constructors : gir_constructor list;
  methods : gir_method list;
  functions : gir_function list;
  record_doc : string option;
  version : string option;
  os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_enum_member = {
  member_name : string;
  member_value : int;
  c_identifier : string;
  member_doc : string option;
  member_version : string option;
  member_os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_enum = {
  enum_name : string;
  enum_c_type : string;
  members : gir_enum_member list;
  functions : gir_function list;
  enum_doc : string option;
  enum_version : string option;
  enum_os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_bitfield_member = {
  flag_name : string;
  flag_value : int;
  flag_c_identifier : string;
  flag_doc : string option;
  flag_version : string option;
  flag_os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_constant = {
  constant_name : string;
  constant_c_type : string;
  value : string;
  value_type : gir_type;
  constant_doc : string option;
  version : string option;
  os : Os_filter.t option;
  introspectable : bool;
  deprecation : gir_deprecation option;
}

type gir_bitfield = {
  bitfield_name : string;
  bitfield_c_type : string;
  flags : gir_bitfield_member list;
  bitfield_doc : string option;
  bitfield_version : string option;
  bitfield_os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_class = {
  class_name : string;
  c_type : string;
  (* glib:get-type — the C function returning the class's registered GType.
     Classes and interfaces always carry one in practice, so generated code
     can emit per-class [get_type] stubs used by signal marshallers to pass
     the expected type to [Gobject.Value.get_object]/[set_object]. *)
  glib_get_type : string option;
  parent : string option;
  implements : string list;
  introspectable : bool;
  abstract : bool;
      (** GIR [abstract="1"]: the class has no instances of its own type. *)
  constructors : gir_constructor list;
  methods : gir_method list;
  properties : gir_property list;
  signals : gir_signal list;
  class_doc : string option;
  version : string option;
  os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

type gir_interface = {
  interface_name : string;
  c_type : string;
  c_symbol_prefix : string;
  glib_type_name : string option;
  glib_get_type : string option;
  prerequisites : string list;
  introspectable : bool;
  methods : gir_method list;
  properties : gir_property list;
  signals : gir_signal list;
  interface_doc : string option;
  version : string option;
  os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

(* Unified entity type for classes, interfaces, and records *)
type entity_kind =
  | Class of gir_class
  | Interface of gir_interface
  | Record of gir_record

type entity = {
  kind : entity_kind;
  name : string;
  c_type : string;
  doc : string option;
  parent : string option; (* None for interfaces *)
  implements : string list; (* Empty for interfaces *)
  constructors : gir_constructor list; (* Empty for interfaces *)
  methods : gir_method list;
  properties : gir_property list;
  signals : gir_signal list;
  version : string option;
  os : Os_filter.t option;
  deprecation : gir_deprecation option;
}

let entity_of_class (cls : gir_class) : entity =
  {
    kind = Class cls;
    name = cls.class_name;
    c_type = cls.c_type;
    doc = cls.class_doc;
    parent = cls.parent;
    implements = cls.implements;
    constructors = cls.constructors;
    methods = cls.methods;
    properties = cls.properties;
    signals = cls.signals;
    version = cls.version;
    os = cls.os;
    deprecation = cls.deprecation;
  }

let entity_of_interface (intf : gir_interface) : entity =
  {
    kind = Interface intf;
    name = intf.interface_name;
    c_type = intf.c_type;
    doc = intf.interface_doc;
    parent = None;
    implements = [];
    constructors = [];
    methods = intf.methods;
    properties = intf.properties;
    signals = intf.signals;
    version = intf.version;
    os = intf.os;
    deprecation = intf.deprecation;
  }

let entity_of_record (rec_ : gir_record) : entity =
  {
    kind = Record rec_;
    name = rec_.record_name;
    c_type = rec_.c_type;
    doc = rec_.record_doc;
    parent = None;
    implements = [];
    constructors = rec_.constructors;
    methods = rec_.methods;
    properties = [];
    signals = [];
    version = rec_.version;
    os = rec_.os;
    deprecation = rec_.deprecation;
  }

let entity_glib_get_type (e : entity) : string option =
  match e.kind with
  | Class cls -> cls.glib_get_type
  | Interface intf -> intf.glib_get_type
  | Record rec_ -> rec_.glib_get_type

(* A generated OCaml class for a GIR Class or Interface *)
type ocaml_class = {
  class_module : string;
  class_type : string;
  class_ml_name : string;
  class_layer1_accessor : string;
}

type type_mapping = {
  ocaml_type : string;
      (** Layer 1 OCaml type expression. Same-namespace classes/records:
          ["Widget.t"], ["Bitset.t"]. Cross-namespace classes/records:
          ["Ocgtk_gdk.Wrappers.Surface.t"], ["Ocgtk_gdk.Wrappers.Rgb_a.t"].
          Same-namespace enums/bitfields: ["Gtk.align"]. Cross-namespace
          enums/bitfields: ["Ocgtk_pango.alignment"]. Primitives: ["int"],
          ["float"], ["string"], ["bool"]. *)
  c_type : string;
      (** The C type name without pointer suffix. Same-namespace: ["GtkWidget"],
          ["GtkBitset"], ["GtkAlign"]. Cross-namespace: ["GdkSurface"],
          ["GdkRGBA"], ["PangoAlignment"]. *)
  c_to_ml : string;
      (** C macro/function that converts a C value to an OCaml [value].
          Same-namespace: ["Val_GtkWidget"]. Cross-namespace:
          ["Val_PangoAlignment"]. Primitives: ["Val_int"], ["caml_copy_double"],
          ["caml_copy_string"]. For records this is the converter for a borrowed
          pointer (["GdkRGBA_copy_to_ml"]); use
          [Record_ownership.c_to_ml_converter] to pick one by ownership. *)
  ml_to_c : string;
      (** C macro/function that converts an OCaml [value] to a C value.
          Same-namespace: ["GtkWidget_val"], ["GtkBitset_val"]. Cross-namespace:
          ["GdkRGBA_val"], ["PangoAlignment_val"]. Primitives: ["Int_val"],
          ["Double_val"], ["String_val"]. *)
  layer2_class : ocaml_class option;
      (** Layer 2 class wrapper info, for GObject classes and interfaces. Used
          by Layer 2 generators for method signatures (e.g. [#widget -> unit])
          and coercion accessors (e.g. [obj#as_widget]).

          Same-namespace classes: [Some {class_module="GWidget"; ...}].
          Cross-namespace classes: [Some {class_module="Ocgtk_gdk"; ...}].
          Records, enums, bitfields and primitives: [None]. A record has the
          same type in both layers. *)
  is_value_type_record : bool;
      (** True for non-opaque records: stack-allocated C structs like
          [graphene_rect_t] or [GdkRGBA]. Affects code generation in two ways:
          1. Out-parameters need [&var] when calling [c_to_ml] (the Val function
          expects a pointer, but the out-param is a stack-allocated value). 2.
          Return values must NOT get [g_object_ref_sink] — these are plain
          structs, not GObjects with floating references.

          True for: same-namespace non-opaque records, cross-namespace
          non-opaque records (any [record_layout] but [Rl_opaque]). False for:
          classes, interfaces, opaque records, enums, bitfields, primitives. *)
  transfer_strategy : transfer_strategy;
      (** How values of the type are copied, referenced and freed. Together with
          a value's GIR transfer annotation it selects the converter; see
          [Record_ownership]. *)
}
(* Ownership strategy for wrapping a C return value into OCaml.

   Combined with the GIR [transfer-ownership] annotation to pick the converter;
   see [Record_ownership]. *)

(** Maps a GIR type to its C and OCaml representations for code generation.

    Used by both Layer 0 (C stubs) and Layer 2 (OCaml class wrappers) generators
    to convert between C and OCaml values.

    {2 Same-namespace vs cross-namespace examples}

    When generating Gtk bindings:

    {b Same-namespace class} ([GtkWidget] within Gtk):
    - [ocaml_type = "Widget.t"]
    - [c_type = "GtkWidget"]
    - [c_to_ml = "Val_GtkWidget"], [ml_to_c = "GtkWidget_val"]
    - [layer2_class = Some {class_module="GWidget"; class_type="widget"; ...}]
    - [is_value_type_record = false]

    {b Cross-namespace class} ([GdkSurface] from Gdk, used in Gtk):
    - [ocaml_type = "Ocgtk_gdk.Wrappers.Surface.t"]
    - [c_type = "GdkSurface"]
    - [c_to_ml = "Val_GdkSurface"], [ml_to_c = "GdkSurface_val"]
    - [layer2_class = Some {class_module="Ocgtk_gdk"; class_type="surface";
       ...}]
    - [is_value_type_record = false]

    {b Same-namespace record} ([GtkBitset] within Gtk):
    - [ocaml_type = "Bitset.t"]
    - [c_type = "GtkBitset"]
    - [c_to_ml = "GtkBitset_copy_to_ml"], [ml_to_c = "GtkBitset_val"]
    - [layer2_class = None]
    - [is_value_type_record = true] (if non-opaque)

    {b Cross-namespace record} ([GdkRGBA] from Gdk, used in Gsk):
    - [ocaml_type = "Ocgtk_gdk.Wrappers.Rgb_a.t"]
    - [c_type = "GdkRGBA"]
    - [c_to_ml = "GdkRGBA_copy_to_ml"], [ml_to_c = "GdkRGBA_val"]
    - [layer2_class = None]
    - [is_value_type_record = true]

    {b Cross-namespace enum} ([PangoAlignment] from Pango, used in Gtk):
    - [ocaml_type = "Ocgtk_pango.alignment"]
    - [c_type = "PangoAlignment"]
    - [c_to_ml = "Val_PangoAlignment"], [ml_to_c = "PangoAlignment_val"]
    - [layer2_class = None]
    - [is_value_type_record = false] *)
and transfer_strategy =
  | Ts_none
      (** No special ownership action: primitives, enums, bitfields, and
          container types. The C value is copied or the OCaml runtime manages
          the memory. *)
  | Ts_string
      (** OCaml always gets a copy of a string. When the caller owns the C
          string, it is freed after the copy. *)
  | Ts_gobject
      (** GObject class or interface: a borrowed value needs a reference of its
          own ([g_object_ref_sink] for a scalar return, [g_object_ref] for an
          array or list element) so the OCaml finalizer always holds a strong
          one. *)
  | Ts_boxed of string
      (** Record with a registered boxed type: copied and freed through GLib.
          The string is the C get-type function name, e.g.
          ["gdk_content_formats_get_type"]. *)
  | Ts_value of string option
      (** Record whose struct holds only public plain data. It has no C pointer
          behind it in OCaml: it is an immutable OCaml record, converted at each
          call. The string is the C get-type function name of a registered type.
      *)
  | Ts_value_pointers
      (** Record with no registered type that is an immutable OCaml record like
          [Ts_value], but whose struct points to other memory. A struct filled
          in for a C call has to be cleared after it. *)
  | Ts_plain_data
      (** Record with no registered type whose struct holds no pointers: copied
          byte for byte, freed with [g_free]. *)
  | Ts_plain_pointers
      (** Record with no registered type whose struct holds pointers that
          [Ts_value_pointers] does not cover, such as [gpointer]. A byte copy
          would share what they point to, so one that C only lends cannot be
          wrapped, and members that return one are not generated. *)
  | Ts_c_owned
      (** Opaque record with no registered type, so no way to copy or free it. C
          owns it for the life of the program and OCaml never frees it. *)
  | Ts_gvariant
  | Ts_gbytes
  | Ts_gerror
      (** [GVariant]: emit [g_variant_ref(result)] for transfer-none returns.
          GVariant is ref-counted but uses its own API rather than the generic
          boxed interface. *)

type gir_namespace = {
  namespace_name : string;
  namespace_version : string;
  namespace_shared_library : string;
  namespace_c_identifier_prefixes : string;
  namespace_c_symbol_prefixes : string;
}

type gir_include = { include_name : string; include_version : string }

type gir_repository = {
  repository_includes : gir_include list;
  repository_c_includes : string list;
  repository_packages : string list;
  repository_doc_format : string option;
      (* <doc:format name=...> of the repository (diagnostics only) *)
}

type record_layout =
  | Rl_opaque
  | Rl_pointers
  | Rl_private_data
  | Rl_value
  | Rl_value_pointers
[@@deriving sexp]

type cross_reference_type =
  | Crt_Class of {
      parent : string option;
      implements : string list; [@sexp.list]
    }
  | Crt_Interface
  | Crt_Record of {
      layout : record_layout;
      get_type_func : string option; [@sexp.option]
    }
  | Crt_Enum
  | Crt_Bitfield
  | Crt_Constant
[@@deriving sexp]

type cross_reference_layer_members = {
  crl_methods : (string * string) list; [@sexp.list]
  crl_constructors : (string * string) list; [@sexp.list]
  crl_signals : (string * string) list; [@sexp.list]
  crl_properties : (string * string) list; [@sexp.list]
}
[@@deriving sexp]

type cross_reference_members = {
  crm_l1 : cross_reference_layer_members;
  crm_l2 : cross_reference_layer_members;
  crm_c_methods : (string * string) list; [@sexp.list]
  crm_c_constructors : (string * string) list; [@sexp.list]
}
[@@deriving sexp]

type cross_reference_entity = {
  cr_name : string;
  cr_type : cross_reference_type;
  cr_c_type : string;
  cr_members : cross_reference_members option; [@sexp.option]
  cr_enum_members : (string * string) list option; [@sexp.option]
}
[@@deriving sexp]

type cross_reference_namespace = {
  cr_namespace_name : string;
  cr_namespace_packages : string list;
  cr_namespace_includes : string list;
  cr_namespace_c_includes : string list;
  cr_entities : cross_reference_entity list;
}
[@@deriving sexp]

module StringMap = Map.Make (String)

type generation_context_namespace_cross_references = {
  ncr_namespace_name : string;
  ncr_namespace_packages : string list;
  ncr_namespace_includes : string list;
  ncr_namespace_c_includes : string list;
  ncr_entities : cross_reference_entity StringMap.t;
}

(** Each namespace's generated OCaml lives in two libraries: layer 1 in the raw
    library ([Ocgio_raw]), layer 2 in the main library ([Ocgio]). The same type
    is named differently from each (see [Module_paths]). *)
type target_library = Raw_library | Main_library

(** The kinds of type a doc reference can link to: those with a generated module
    or enumeration type. *)
type doc_type_kind =
  | Dk_class
  | Dk_interface
  | Dk_record
  | Dk_enum
  | Dk_bitfield

type doc_member_names = {
  dm_methods : string StringMap.t;
  dm_constructors : string StringMap.t;
  dm_signals : string StringMap.t;
  dm_properties : string StringMap.t;
      (** The accessor a property reference links to. *)
}
(** The members a type emits at one layer: GIR name to OCaml name. Signal and
    property names are in GIR form, with hyphens. *)

type doc_type_members = { dm_l1 : doc_member_names; dm_l2 : doc_member_names }
(** The members a type emits at each layer (see [Emitted_members]). *)

type doc_c_member_kind = Dc_method | Dc_constructor | Dc_enum_member

type doc_c_symbol = {
  dc_kind : doc_c_member_kind;
  dc_type : string;  (** The GIR name of the type that declares it. *)
  dc_member : string;  (** Its GIR name. *)
}
(** A method, constructor, or enumeration or bitfield member, found by its C
    identifier. *)

type doc_index_namespace = {
  di_types : doc_type_kind StringMap.t;
  di_constants : string StringMap.t;  (** GIR name to OCaml value name. *)
  di_members : doc_type_members StringMap.t;
      (** By GIR type name. Another namespace has them only when its references
          file lists members. *)
  di_enum_members : string StringMap.t StringMap.t;
      (** By enumeration or bitfield GIR name, then by member name in upper case
          with underscores: the polymorphic variant tag. Likewise for another
          namespace. *)
  di_c_types : string StringMap.t;  (** C type name to GIR type name. *)
  di_c_constants : string StringMap.t;
      (** C identifier to GIR constant name. *)
  di_c_symbols : doc_c_symbol StringMap.t;
      (** By C identifier. Likewise for another namespace. *)
  di_members_listed : bool;
      (** Whether the member tables are filled: always for the current
          namespace, and for another one when its references file lists members.
          An older file has no member tables, so its members can't be checked.
      *)
}
(** What a doc reference into one namespace can link to: its generated types,
    constants and members, keyed by GIR name and by C name (see [Doc_index]). *)

type doc_index = doc_index_namespace StringMap.t
(** The namespaces a doc reference can link into, keyed by GIR namespace name:
    the current one and those with a references file. *)

type 'a per_layer = { l1 : 'a; l2 : 'a }

type generation_context = {
  namespace : gir_namespace;
  repository : gir_repository;
  classes : gir_class list;
  interfaces : gir_interface list;
  enums : gir_enum list;
  bitfields : gir_bitfield list;
  records : gir_record list;
  constants : gir_constant list;
  module_groups : (string, string) Hashtbl.t per_layer;
      (* class_name -> combined_module_name *)
  current_cycle_classes : string list;
      (* Class names in the current cyclic module being generated *)
  cross_references : generation_context_namespace_cross_references StringMap.t;
  target_library : target_library;
      (* Library the code being generated belongs to; decides module paths *)
  doc_index : doc_index; (* What doc references can link to; see [Doc_index] *)
}
