(**************************************************************************)
(*                ocgtk - OCaml bindings for GTK4                         *)
(*                                                                        *)
(*    This program is free software; you can redistribute it              *)
(*    and/or modify it under the terms of the GNU Library General         *)
(*    Public License version 2, as published by the                       *)
(*    Free Software Foundation with the exception described in file       *)
(*    COPYING which comes with the library.                               *)
(*                                                                        *)
(*    Based on lablgtk3 (https://github.com/garrigue/lablgtk)             *)
(*                                                                        *)
(**************************************************************************)

(** GObject type system and object model for GTK4 *)

(** {2 Core Types} *)

type -'a obj
(** Type for GObject instances. The type parameter provides type safety. *)

type 'a record
(** Type for GIR records (C structs and boxed types), such as
    [[ `gdk_rgb_a ] Gobject.record]. A record is not a GObject: it has no
    properties, signals or parent type, so none of the functions on {!obj} apply
    to it. The tag names the namespace and the record, so records with the same
    name in two libraries have different types. *)

type g_type
(** GType identifier — opaque; use [Type.equal] to compare, [Type.to_int] for
    formatting *)

type g_value
(** GValue container for generic values *)

type g_closure
(** GClosure for signal callbacks *)

(** {2 Object Operations} *)

val get_type : 'a obj -> g_type
(** Get the GType of an object *)

external unsafe_cast : 'a obj -> 'b obj = "%identity"
(** Unsafe cast between object types *)

external coerce : 'a obj -> unit obj = "%identity"
(** Safe coercion to generic object *)

external same : 'a obj -> 'b obj -> bool = "ml_gobject_same"
(** [same a b] is [true] iff [a] and [b] wrap the same underlying GObject
    pointer. Two extractions of the same GObject (e.g. successive
    [Gobject.Value.get_object] calls in a signal callback) allocate distinct
    OCaml custom blocks, so [Stdlib.(==)] always returns [false]. Use [same]
    when the intent is identity comparison.

    [Stdlib.(=)], [Stdlib.compare], and [Hashtbl.hash] also operate on pointer
    identity for [obj] values (the custom block installs a pointer-compare /
    pointer-hash); [same] is the explicit form. *)

val get_ref_count : 'a obj -> int
(** Get reference count (for debugging). There is no public GLib accessor for
    it; the binding reads the GObject struct field directly. *)

val release_collected : unit -> unit
(** Releases the objects that belonged to garbage collected OCaml values. An
    object is freed if this was its last reference, which can run signal
    handlers such as [on_destroy].

    You rarely need to call this, because it happens automatically the next time
    the main loop runs. In a program without a main loop, it happens at the end
    of a later major collection. It can't happen during the collection itself,
    because signal handlers can't run then.

    To free unused objects at a known point, call [Gc.full_major ()] and then
    this function. Only call it on the thread that uses GTK. *)

val release_on_this_thread : unit -> unit
(** Makes the calling thread the one that releases objects in a program without
    a main loop. It is the thread that the program started on until you call
    this.

    [Ocgtk.Main.init] calls this for you, because GTK only works on the thread
    that initialised it. On macOS that has to be the thread that the program
    started on. A main loop always releases objects on the thread that runs it.
*)

(** {2 Type System} *)

module Type : sig
  type t = g_type

  val equal : t -> t -> bool
  (** Test two GTypes for identity *)

  val to_int : t -> int
  (** Expose the underlying integer (for logging/debugging only) *)

  val name : t -> string
  (** Get type name *)

  val from_name : string -> t
  (** Get type from name *)

  val parent : t -> t
  (** Get parent type *)

  val is_a : t -> t -> bool
  (** Check type hierarchy *)

  val invalid : t
  val none : t
  val interface : t
  val char_ : t
  val uchar : t
  val boolean : t
  val int_ : t
  val uint : t
  val long : t
  val ulong : t
  val int64 : t
  val uint64 : t
  val enum : t
  val flags : t
  val float_ : t
  val double : t
  val string : t
  val pointer : t
  val boxed : t
  val param : t
  val object_ : t
end

(** {2 GValue Operations} *)

module Value : sig
  type t = g_value

  val create : g_type -> t
  (** Create and initialize a GValue with the given type *)

  val create_empty : unit -> t
  (** Create an uninitialized GValue *)

  val init : t -> g_type -> unit
  (** Initialize a GValue with a type *)

  val reset : t -> unit
  (** Reset a GValue (clear and reinitialize) *)

  val get_type : t -> g_type
  (** Get the type of a GValue *)

  (** {3 Type-specific getters/setters}

      Every typed setter raises [Invalid_argument] when the GValue does not hold
      the corresponding type — GLib would only log a critical and leave the
      GValue untouched, silently doing nothing from OCaml's perspective. *)

  val get_int : t -> int
  val set_int : t -> int -> unit
  val get_uint : t -> int
  val set_uint : t -> int -> unit
  val get_boolean : t -> bool
  val set_boolean : t -> bool -> unit

  val get_string : t -> string
  (** Get a string from a GValue of [Type.string]. A NULL string (e.g. an unset
      string property) maps to [""], because generated bindings declare string
      parameters non-nullable. *)

  val set_string : t -> string -> unit
  (** Set the GValue's string; GLib takes its own copy. *)

  val get_float : t -> float
  val set_float : t -> float -> unit
  val get_double : t -> float
  val set_double : t -> float -> unit

  val get_int64 : t -> int64
  (** Get a 64-bit integer from a GValue of G_TYPE_INT64. *)

  val set_int64 : t -> int64 -> unit
  (** Set a 64-bit integer on a GValue of G_TYPE_INT64. *)

  val get_variant : t -> Gvariant.t
  (** Get a GVariant from a GValue of G_TYPE_VARIANT. The returned value is a
      new reference (ref-counted); the caller may use it freely and the OCaml GC
      will unref it when the value is collected. *)

  val set_variant : t -> Gvariant.t -> unit
  (** Set a GVariant on a GValue of G_TYPE_VARIANT. Transfer-none: the GValue
      takes its own reference. *)

  val get_enum_int : t -> int
  (** Get the raw integer value of a GValue holding an enum type. Raises
      [Invalid_argument] if the GValue does not hold an enum type. *)

  val set_enum_int : t -> int -> unit
  (** Set the raw integer value of a GValue holding an enum type. Raises
      [Invalid_argument] if the GValue does not hold an enum type. *)

  val get_flags_int : t -> int
  (** Get the raw integer bitmask of a GValue holding a flags type. Raises
      [Invalid_argument] if the GValue does not hold a flags type. *)

  val set_flags_int : t -> int -> unit
  (** Set the raw integer bitmask of a GValue holding a flags type. Raises
      [Invalid_argument] if the GValue does not hold a flags type. *)

  val get_boxed : t -> 'a record
  (** Get a boxed GIR record from a GValue holding a boxed GType.

      The return type is ['a record] so the result can be ascribed any generated
      record type. Nothing checks the choice, so ascribe the record type
      matching the GValue's boxed GType at the call site, e.g.
      [(Gobject.Value.get_boxed v : Ocgtk.Tree_iter.t)].

      The returned block carries a [g_boxed_copy] of the boxed data, so the
      OCaml GC frees it with the type's own [g_boxed_free] when the block is
      collected. Raises
      {{:https://ocaml.org/manual/5.3/api/Stdlib.html#EXCEPTIONInvalid_argument}Invalid_argument}
      if the GValue does not hold a boxed type.

      A plain data type such as [Ocgdk.Rectangle] is an OCaml record, not a
      ['a record]. Use its own [of_value] and [to_value]. *)

  val set_boxed : t -> 'a record -> unit
  (** Set a boxed GIR record on a GValue holding a boxed GType. The argument
      must be a gir_record custom block created by the ocgtk GIR record
      infrastructure. [g_value_set_boxed] copies the data with the *GValue's*
      type, so the record's own GType must be a registered boxed subtype of the
      GValue's type. Raises [Invalid_argument] if the record's GType is missing,
      not boxed, or incompatible with the GValue's type, and [Failure] if the
      argument is not a gir_record custom block. Transfer-none: the GValue
      copies the data via [g_boxed_copy] internally. The caller must ascribe the
      correct record type at the call site. *)

  val get_object : t -> g_type -> 'a obj option
  (** Get a GObject from a GValue of an object type. The [g_type] argument is
      the expected object type, validated at runtime: the phantom type on
      ['a obj] is erased, so this is the only check the caller actually gets.
      The stored object's concrete GType must be a subtype of the expected type
      — generated marshallers pass the parameter class's GType
      ([<module>.gtype ()]) here. [None] means the stored pointer is NULL; a
      wrong-typed GValue or a type mismatch raises [Invalid_argument]. *)

  val set_object : t -> g_type -> 'a obj option -> unit
  (** Set a GObject on a GValue of an object type. The [g_type] argument is the
      expected object type of the parameter: the object's concrete type must be
      a subtype of it, and (as before) compatible with the GValue's own type.
      [None] stores NULL, but still requires the GValue's type to be a subtype
      of the expected type. *)

  val get_object_exn : t -> g_type -> 'a obj
  (** Get a GObject from a GValue, raising [Failure] if the value is NULL. Use
      this when the GIR declares the parameter non-nullable. The [g_type]
      argument is validated like [get_object]. *)

  val get_object_pointer : t -> g_type -> 'a obj option
  (** Like [get_object], for a GValue that holds an object as a plain pointer
      ([G_TYPE_POINTER]), such as the event of [GdkSurface::event]. The pointer
      must be to a live object, which can't be checked. *)

  val get_object_pointer_exn : t -> g_type -> 'a obj
  (** Like [get_object_pointer], raising [Failure] if the pointer is NULL. *)

  val set_object_exn : t -> g_type -> 'a obj -> unit
  (** Set a non-nullable GObject on a GValue, validated like [set_object]. *)
end

(** {2 Properties} *)

module Property : sig
  val get_value : 'a obj -> name:string -> g_value -> unit
  (** Get property value into a GValue. Raises [Invalid_argument] if the
      object's type has no property of that name. *)

  val set_value : 'a obj -> name:string -> g_value -> unit
  (** Set property from a GValue. Raises [Invalid_argument] if the object's type
      has no property of that name. *)

  val get_type : 'a obj -> name:string -> g_type
  (** Get the type of a property *)

  val freeze_notify : 'a obj -> unit
  (** Freeze property change notifications *)

  val thaw_notify : 'a obj -> unit
  (** Thaw property change notifications *)

  val notify : 'a obj -> name:string -> unit
  (** Emit property change notification *)
end

(** {2 Closures} *)

module Closure : sig
  type t = g_closure

  type args
  (** Opaque type for closure arguments *)

  type argv = { result : g_value; nargs : int; args : args }
  (** Closure invocation context. Fully self-contained: every GValue it carries
      is an OCaml-owned deep copy of the invocation's parameters, so reading the
      fields is safe at any time — including after the callback has returned, if
      argv is retained. The exceptions are {!borrow_record} and the
      [set_closure_arg] function of a record module. They work on the original
      parameter, and raise [Failure] once the callback has returned. *)

  val create : (argv -> unit) -> t
  (** Create a closure from an OCaml callback. The callback receives an argv
      snapshot it may retain beyond the callback's own lifetime. *)

  val nth : argv -> pos:int -> g_value
  (** Get the nth argument. Raises [Invalid_argument] if [pos] is out of bounds.
  *)

  val result : argv -> g_value
  (** Get the result GValue *)

  val get_result_type : argv -> g_type
  (** Get the expected result type *)

  val get_type : argv -> pos:int -> g_type
  (** Get the type of an argument. Raises [Invalid_argument] if [pos] is out of
      bounds. *)

  val set_result : argv -> g_value -> unit
  (** Set the result value *)

  val borrow_record : argv -> pos:int -> 'a record
  (** Get the nth argument, which must be a record, without copying it. If the
      callback changes the record, the code that emitted the signal sees the
      change.

      The record can only be used until the callback returns, because C may free
      it after that. Using it later raises [Failure]. To keep the record, copy
      it with the [copy] function of its module.

      You choose the record type of the result, and nothing checks that it is
      the right one. Use the type that the documentation of the signal gives.

      Raises [Invalid_argument] if there is no argument at [pos], or if it isn't
      a record. Raises [Failure] if the argument is NULL, or if the callback has
      already returned. *)
end

(** {2 Signals} *)

module Signal : sig
  type handler_id
  (** Signal handler identifier. Abstract so that arbitrary integers cannot be
      passed where a handler is expected. *)

  val connect :
    'a obj -> name:string -> callback:g_closure -> after:bool -> handler_id
  (** Connect a closure to a signal *)

  val connect_simple :
    'a obj -> name:string -> callback:(unit -> unit) -> after:bool -> handler_id
  (** Connect a simple callback with no arguments *)

  val disconnect : 'a obj -> handler_id -> unit
  (** Disconnect a signal handler *)

  val handler_block : 'a obj -> handler_id -> unit
  (** Temporarily block a signal handler *)

  val handler_unblock : 'a obj -> handler_id -> unit
  (** Unblock a signal handler *)

  val handler_is_connected : 'a obj -> handler_id -> bool
  (** Check if a handler is connected *)

  val emit_by_name : 'a obj -> name:string -> unit
  (** Emit a signal by name *)
end
