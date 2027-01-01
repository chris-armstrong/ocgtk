(** Types for GIR generation overrides.

    Overrides are s-expression-based configuration entries that control
    generation behaviour per-entity (ignore, version override, OS guard). They
    are parsed by {!Override_parser} and applied by {!Override_apply} before the
    generation pipeline builds its type-mapping context. *)

type version_spec = { vs_version : string; vs_namespace : string option }
[@@deriving sexp, eq]
(** Version string plus an optional cross-namespace override.
    [vs_namespace = None] means use the current library's check macro;
    [vs_namespace = Some "Pango"] means use [PANGO_VERSION_CHECK]. *)

(** What to do for a specific entity or sub-component. *)
type override_action = Ignore | Set_version of version_spec
[@@deriving sexp, eq]

type parameter_change =
  | Length_of of { string : string; length_unit : Types.string_length_unit }
      (** [(length_of s)] or [(characters_of s)]: the parameter is the length of
          the string parameter [s], in bytes or characters. *)
  | Elements_per_length of int
      (** [(elements_per_length n)]: the parameter is an array that C fills in,
          with [n] elements for each one its length parameter counts. *)
[@@deriving sexp, eq]

type parameter_override = { parameter_name : string; change : parameter_change }
[@@deriving sexp, eq]

type component_override = {
  component_name : string;
  action : override_action option;
  os : Os_filter.t option;
  default : string option;
      (** [(default v)], on record fields only: what the field reads as when the
          installed library lacks it, and what [make] uses when the caller
          leaves it out. *)
  non_null : bool;
      (** [(non_null)], on record fields only: a pointer that C never sets to
          [NULL]. *)
  readonly : bool;
      (** [(readonly)], on record fields only: the field gets no setter. *)
  length : string option;
      (** [(length f)], on record fields only: the field points to an array, and
          the field [f] holds the number of elements. *)
  parameters : parameter_override list;
      (** [(parameter p ...)], on methods and constructors only. *)
  borrows_from : Types.borrow option;
      (** [(borrows_from self)] or [(borrows_from p)], on methods and
          constructors only: the result points into the value the method is
          called on, or into the parameter [p]. [copy] after the name gives the
          result a copy of it. *)
  requires : string option;
      (** [(requires f)], on methods only: the function follows the record's
          field [f] without checking it for [NULL]. *)
  is_borrowed : bool;
      (** [(transfer none)], on methods only: C keeps the result, although GIR
          says that the caller owns it. *)
}
[@@deriving sexp, eq]
(** Override for a sub-component of an entity (method, property, etc.).
    [action = None] with [os = Some _] means "keep the component, but guard it
    with an OS-conditional in the C stub". *)

type class_override = {
  class_name : string;
  class_action : override_action option;
  class_os : Os_filter.t option;
  constructors : component_override list;
  methods : component_override list;
  properties : component_override list;
  signals : component_override list;
}
[@@deriving sexp, eq]
(** Override for a class. *)

type interface_override = {
  interface_name : string;
  interface_action : override_action option;
  interface_os : Os_filter.t option;
  methods : component_override list;
  properties : component_override list;
  signals : component_override list;
}
[@@deriving sexp, eq]
(** Override for an interface. *)

type record_override = {
  record_name : string;
  record_action : override_action option;
  record_os : Os_filter.t option;
  owns_pointers : bool;
      (** [(ownership deep)]: whatever the fields point to stays valid for as
          long as a copy of the record or a reference to it. *)
  keeps_alive : string option;
      (** [(keeps_alive m)]: the record points into the object that its method
          [m] returns, so the OCaml value has to keep that object alive. *)
  fields : component_override list;
  constructors : component_override list;
  methods : component_override list;
  functions : component_override list;
      (** Record-level functions. Parsed from [(function ...)] inside a
          [(record ...)] block. Distinct from top-level
          [library_overrides.functions] (namespace-level). *)
}
[@@deriving sexp, eq]
(** Override for a record. *)

type enum_override = {
  enum_name : string;
  enum_action : override_action option;
  enum_os : Os_filter.t option;
  members : component_override list;
  functions : component_override list;
}
[@@deriving sexp, eq]
(** Override for an enumeration. *)

type bitfield_override = {
  bitfield_name : string;
  bitfield_action : override_action option;
  bitfield_os : Os_filter.t option;
  flags : component_override list;
      (** Populated from [(member ...)] in the sexp (same keyword as enum
          members). *)
}
[@@deriving sexp, eq]
(** Override for a bitfield.

    The sexp format uses [(member NAME ...)] for bitfield members, matching the
    enum keyword. The parser maps this to the [flags] field. *)

type header_override = { header_path : string; header_os : Os_filter.t option }
[@@deriving sexp, eq]
(** Override for a C [#include] header emitted in the generated [*_decls.h]
    file. [header_os = Some (Os_only ["linux"])] wraps the include in
    [#ifdef __linux__]. *)

type library_overrides = {
  library_name : string;
  classes : class_override list;
  interfaces : interface_override list;
  records : record_override list;
  enums : enum_override list;
  bitfields : bitfield_override list;
  functions : component_override list;
      (** Standalone namespace-level functions. Parsed from [(function ...)] at
          the top level of the [(overrides ...)] form, not nested inside any
          entity. *)
  headers : header_override list;
      (** C [#include] headers with optional OS guards. *)
}
[@@deriving sexp, eq]
(** Top-level overrides container. *)
