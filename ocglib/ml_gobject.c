/**************************************************************************/
/*                ocgtk - OCaml bindings for GTK4                         */
/*                                                                        */
/*    This program is free software; you can redistribute it              */
/*    and/or modify it under the terms of the GNU Library General         */
/*    Public License version 2, as published by the           */
/*    Free Software Foundation with the exception described in file       */
/*    COPYING which comes with the library.                               */
/*                                                                        */
/*    Based on lablgtk3 /https://github.com/garrigue/lablgtk/             */
/*                                                                        */
/**************************************************************************/

/* Full GObject C bindings for ocgtk 
 *
 * This file provides comprehensive GObject functionality:
 * - Object reference counting
 * - Type system queries
 * - GValue handling (all standard types)
 * - Property get/set
 * - Signal connection/disconnection
 * - Closure marshalling
 */

#include <string.h>
#include <glib.h>
#include <glib-object.h>

#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/custom.h>
#include <caml/version.h>

#include "wrappers.h"
#include "value_kinds.h"

/* ==================================================================== */
/* GObject Reference Counting */
/* ==================================================================== */

CAMLprim value ml_g_object_ref(value obj)
{
    CAMLparam1(obj);

    if (obj == Val_unit || ml_gobject_ext_of_val(obj) == NULL)
        caml_invalid_argument("g_object_ref: NULL object");

    g_object_ref(GObject_ext_of_val(obj));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_object_unref(value obj)
{
    CAMLparam1(obj);

    if (obj == Val_unit || ml_gobject_ext_of_val(obj) == NULL)
        CAMLreturn(Val_unit);

    g_object_unref(GObject_ext_of_val(obj));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_object_get_ref_count(value obj)
{
    CAMLparam1(obj);

    if (obj == Val_unit || ml_gobject_ext_of_val(obj) == NULL)
        caml_invalid_argument("g_object_get_ref_count: NULL object");

    GObject *gobj = GObject_ext_of_val(obj);
    /* No public accessor exists: GLib has no g_object_ref_count(), and the
     * field is marked private in the header - but it is part of the public
     * struct definition whose layout is ABI-frozen, and GLib's own unit
     * tests read it directly. Same approach as lablgtk3. */
    CAMLreturn(Val_int(gobj->ref_count));
}


/* ==================================================================== */
/* Type System Queries */
/* ==================================================================== */

CAMLprim value ml_g_object_get_type(value obj)
{
    CAMLparam1(obj);
    GObject *gobj;

    if (obj == Val_unit || ml_gobject_ext_of_val(obj) == NULL)
        caml_invalid_argument("g_object_get_type: NULL object");

    gobj = G_OBJECT(ml_gobject_ext_of_val(obj));
    CAMLreturn(Val_long(G_OBJECT_TYPE(gobj)));
}

CAMLprim value ml_g_type_name(value type)
{
    CAMLparam1(type);
    CAMLlocal1(result);

    const char *name = g_type_name(Long_val(type));
    if (name == NULL)
        result = caml_copy_string("<invalid type>");
    else
        result = caml_copy_string(name);

    CAMLreturn(result);
}

CAMLprim value ml_g_type_from_name(value name)
{
    CAMLparam1(name);
    GType type = g_type_from_name(String_val(name));
    CAMLreturn(Val_long(type));
}

CAMLprim value ml_g_type_parent(value type)
{
    CAMLparam1(type);
    GType parent = g_type_parent(Long_val(type));
    CAMLreturn(Val_long(parent));
}

CAMLprim value ml_g_type_is_a(value type, value is_a_type)
{
    CAMLparam2(type, is_a_type);
    gboolean result = g_type_is_a(Long_val(type), Long_val(is_a_type));
    CAMLreturn(Val_bool(result));
}

CAMLprim value ml_g_type_of_fundamental(value fund_int)
{
    CAMLparam1(fund_int);
    int fund = Int_val(fund_int);
    GType type = G_TYPE_INVALID;

    switch (fund) {
        case 0: type = G_TYPE_INVALID; break;
        case 1: type = G_TYPE_NONE; break;
        case 2: type = G_TYPE_INTERFACE; break;
        case 3: type = G_TYPE_CHAR; break;
        case 4: type = G_TYPE_UCHAR; break;
        case 5: type = G_TYPE_BOOLEAN; break;
        case 6: type = G_TYPE_INT; break;
        case 7: type = G_TYPE_UINT; break;
        case 8: type = G_TYPE_LONG; break;
        case 9: type = G_TYPE_ULONG; break;
        case 10: type = G_TYPE_INT64; break;
        case 11: type = G_TYPE_UINT64; break;
        case 12: type = G_TYPE_ENUM; break;
        case 13: type = G_TYPE_FLAGS; break;
        case 14: type = G_TYPE_FLOAT; break;
        case 15: type = G_TYPE_DOUBLE; break;
        case 16: type = G_TYPE_STRING; break;
        case 17: type = G_TYPE_POINTER; break;
        case 18: type = G_TYPE_BOXED; break;
        case 19: type = G_TYPE_PARAM; break;
        case 20: type = G_TYPE_OBJECT; break;
    }

    CAMLreturn(Val_long(type));
}

/* ==================================================================== */
/* GValue Handling */
/* ==================================================================== */

/* Wrapper tracking a GValue owned by the OCaml GC. There is deliberately no
 * "initialized" bookkeeping flag: GLib can initialize the embedded GValue
 * behind our back (e.g. g_object_get_property auto-initializes an empty
 * GValue, documented since GLib 2.60), so the only reliable ground truth
 * is the GValue's own g_type field. g_value_unset is a no-op on a zeroed
 * GValue, so the finalizer can call it unconditionally. */
typedef struct {
    GValue gvalue;
} ml_gvalue;

/* Custom block operations for GValue */
static void finalize_gvalue(value val)
{
    ml_gvalue *mlgv = (ml_gvalue *)Data_custom_val(val);
    /* Safe on a zeroed GValue: g_value_unset clears "the current value in
       value (if any)" and is a no-op when g_type is 0. Calling it
       unconditionally is what keeps GLib-initialized values from leaking
       their contents (copied strings, boxed copies, object references). */
    ml_release_later(&mlgv->gvalue);
}

struct custom_operations ocgtk_gvalue_ops = {
    "ocgtk.gvalue",
    finalize_gvalue,
    custom_compare_default,
    custom_hash_default,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default
};

CAMLprim value ml_g_value_new(void)
{
    CAMLparam0();
    CAMLlocal1(val);

    val = caml_alloc_custom(&ocgtk_gvalue_ops, sizeof(ml_gvalue), 0, 1);
    ml_gvalue *mlgv = (ml_gvalue *)Data_custom_val(val);
    memset(&mlgv->gvalue, 0, sizeof(GValue));

    CAMLreturn(val);
}

GValue *GValue_val(value val)
{
    ml_gvalue *mlgv = (ml_gvalue *)Data_custom_val(val);
    return &mlgv->gvalue;
}

CAMLprim value ml_g_value_init_gtype(value val, value gtype)
{
    CAMLparam2(val, gtype);
    ml_gvalue *mlgv = (ml_gvalue *)Data_custom_val(val);
    /* GLib refuses (with a critical) to re-initialize a live GValue, which
       would silently discard its previous contents on the binding side.
       Reject it the same way the typed getters reject wrong-kind values. */
    if (mlgv->gvalue.g_type != 0)
        caml_invalid_argument("g_value_init: value already initialized");
    g_value_init(&mlgv->gvalue, (GType)Long_val(gtype));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_value_reset(value val)
{
    CAMLparam1(val);
    ml_gvalue *mlgv = (ml_gvalue *)Data_custom_val(val);
    /* g_value_reset asserts G_IS_VALUE, which a zeroed GValue fails */
    if (mlgv->gvalue.g_type != 0)
        g_value_reset(&mlgv->gvalue);
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_value_get_gtype(value val)
{
    CAMLparam1(val);
    GValue *gv = GValue_val(val);
    CAMLreturn(Val_long(G_VALUE_TYPE(gv)));
}

/* Type-specific getters/setters */

CAMLprim value ml_g_value_get_int(value val)
{
    CAMLparam1(val);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_INT(gv))
        caml_invalid_argument("g_value_get_int: not an int");
    CAMLreturn(Val_int(g_value_get_int(gv)));
}

CAMLprim value ml_g_value_set_int(value val, value i)
{
    CAMLparam2(val, i);
    GValue *gv = GValue_val(val);
    /* GLib's g_return_if_fail on wrong-typed GValues silently does nothing;
       reject the same way the getters do. */
    if (!G_VALUE_HOLDS_INT(gv))
        caml_invalid_argument("g_value_set_int: not an int");
    g_value_set_int(gv, Int_val(i));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_value_get_uint(value val)
{
    CAMLparam1(val);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_UINT(gv))
        caml_invalid_argument("g_value_get_uint: not a uint");
    CAMLreturn(Val_int(g_value_get_uint(gv)));
}

CAMLprim value ml_g_value_set_uint(value val, value i)
{
    CAMLparam2(val, i);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_UINT(gv))
        caml_invalid_argument("g_value_set_uint: not a uint");
    g_value_set_uint(gv, Int_val(i));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_value_get_boolean(value val)
{
    CAMLparam1(val);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_BOOLEAN(gv))
        caml_invalid_argument("g_value_get_boolean: not a boolean");
    CAMLreturn(Val_bool(g_value_get_boolean(gv)));
}

CAMLprim value ml_g_value_set_boolean(value val, value b)
{
    CAMLparam2(val, b);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_BOOLEAN(gv))
        caml_invalid_argument("g_value_set_boolean: not a boolean");
    g_value_set_boolean(gv, Bool_val(b));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_value_get_string(value val)
{
    CAMLparam1(val);
    CAMLlocal1(result);

    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_STRING(gv))
        caml_invalid_argument("g_value_get_string: not a string");

    const char *str = g_value_get_string(gv);
    /* g_value_get_string is nullable: unset string properties read back
       as NULL. Generated bindings declare string parameters non-nullable,
       so the binding maps NULL to "" rather than exposing an option. */
    if (str == NULL)
        result = caml_copy_string("");
    else
        result = caml_copy_string(str);

    CAMLreturn(result);
}

CAMLprim value ml_g_value_set_string(value val, value str)
{
    CAMLparam2(val, str);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_STRING(gv))
        caml_invalid_argument("g_value_set_string: not a string");
    g_value_set_string(gv, String_val(str));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_value_get_float(value val)
{
    CAMLparam1(val);
    CAMLlocal1(result);

    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_FLOAT(gv))
        caml_invalid_argument("g_value_get_float: not a float");

    result = caml_copy_double(g_value_get_float(gv));
    CAMLreturn(result);
}

CAMLprim value ml_g_value_set_float(value val, value f)
{
    CAMLparam2(val, f);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_FLOAT(gv))
        caml_invalid_argument("g_value_set_float: not a float");
    g_value_set_float(gv, (float)Double_val(f));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_value_get_double(value val)
{
    CAMLparam1(val);
    CAMLlocal1(result);

    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_DOUBLE(gv))
        caml_invalid_argument("g_value_get_double: not a double");

    result = caml_copy_double(g_value_get_double(gv));
    CAMLreturn(result);
}

CAMLprim value ml_g_value_set_double(value val, value d)
{
    CAMLparam2(val, d);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_DOUBLE(gv))
        caml_invalid_argument("g_value_set_double: not a double");
    g_value_set_double(gv, Double_val(d));
    CAMLreturn(Val_unit);
}

/* Some classes, such as GdkEvent, don't inherit from GObject. */
static gboolean holds_instance(const GValue *gv)
{
    return G_VALUE_HOLDS_OBJECT(gv) || G_TYPE_IS_INSTANTIATABLE(G_VALUE_TYPE(gv));
}

static value instance_of_gvalue(const GValue *gv, GType expected)
{
    CAMLparam0();
    CAMLlocal2(result, wrapped);

    gpointer obj = g_value_peek_pointer(gv);
    if (obj == NULL)
        CAMLreturn(Val_int(0)); /* None */

    /* The phantom type on the OCaml side is erased at runtime, so the stored
       object's concrete GType is the only check callers actually get. Reject
       a mismatch here instead of handing back a block the caller will misuse. */
    if (!g_type_is_a(G_TYPE_FROM_INSTANCE(obj), expected)) {
        char msg[256];
        snprintf(msg, sizeof(msg),
            "g_value_get_object: stored object type '%s' is not a subtype of expected type '%s'",
            g_type_name(G_TYPE_FROM_INSTANCE(obj)), g_type_name(expected));
        caml_invalid_argument(msg);
    }

    /* The pointer is borrowed from the GValue, but ml_gobject_val_of_ext's
       finalizer unconditionally unrefs whatever it wraps once the OCaml
       wrapper is collected. Without this ref, that unref has no matching ref
       of its own: it silently steals one from whoever else owns the object
       (e.g. the widget's parent), eventually destroying a still-live,
       still-displayed widget out from under the running UI. */
    ml_object_ref(obj);

    result = ml_gobject_val_of_ext(obj);
    wrapped = caml_alloc(1, 0); /* Some */
    Store_field(wrapped, 0, result);
    CAMLreturn(wrapped);
}

CAMLprim value ml_g_value_get_object(value val, value expected_type)
{
    CAMLparam2(val, expected_type);
    const GValue *gv = GValue_val(val);
    if (!holds_instance(gv))
        caml_invalid_argument("g_value_get_object: not an object");
    CAMLreturn(instance_of_gvalue(gv, GType_val(expected_type)));
}

CAMLprim value ml_g_value_get_object_pointer(value val, value expected_type)
{
    CAMLparam2(val, expected_type);
    const GValue *gv = GValue_val(val);
    if (!holds_instance(gv) && !G_VALUE_HOLDS_POINTER(gv))
        caml_invalid_argument("g_value_get_object_pointer: not a pointer");
    CAMLreturn(instance_of_gvalue(gv, GType_val(expected_type)));
}

CAMLprim value ml_g_value_set_object(value val, value obj, value expected_type)
{
    CAMLparam3(val, obj, expected_type);
    GValue *gv = GValue_val(val);
    GType expected = GType_val(expected_type);
    if (!G_VALUE_HOLDS_OBJECT(gv))
        caml_invalid_argument("g_value_set_object: not an object");

    GObject *gobj = NULL;

    if (obj != Val_unit && ml_gobject_ext_of_val(obj) != NULL)
        gobj = G_OBJECT(ml_gobject_ext_of_val(obj));

    /* The caller ascribes the expected type at the call site; validate the
       concrete object against it, in addition to the GValue compatibility
       check below (g_value_set_object would otherwise silently reject via
       g_value_type_compatible's assert). */
    if (gobj != NULL && !g_type_is_a(G_OBJECT_TYPE(gobj), expected)) {
        char msg[256];
        snprintf(msg, sizeof(msg),
            "g_value_set_object: object type '%s' is not a subtype of expected type '%s'",
            G_OBJECT_TYPE_NAME(gobj), g_type_name(expected));
        caml_invalid_argument(msg);
    }

    if (gobj != NULL &&
        !g_value_type_compatible(G_OBJECT_TYPE(gobj), G_VALUE_TYPE(gv)))
        caml_invalid_argument("g_value_set_object: object type incompatible with GValue");

    g_value_set_object(gv, gobj);
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_value_set_object_null(value val, value expected_type)
{
    CAMLparam2(val, expected_type);
    GValue *gv = GValue_val(val);
    GType expected = GType_val(expected_type);
    if (!G_VALUE_HOLDS_OBJECT(gv))
        caml_invalid_argument("g_value_set_object_null: not an object");
    /* Even with no object to store, the GValue's type must belong to the
       expected object type — otherwise the caller is writing into a value
       typed for something else. */
    if (!g_type_is_a(G_VALUE_TYPE(gv), expected)) {
        char msg[256];
        snprintf(msg, sizeof(msg),
            "g_value_set_object: GValue type '%s' is not a subtype of expected type '%s'",
            g_type_name(G_VALUE_TYPE(gv)), g_type_name(expected));
        caml_invalid_argument(msg);
    }
    g_value_set_object(gv, NULL);
    CAMLreturn(Val_unit);
}

/* --- int64 --- */

CAMLprim value ml_g_value_get_int64(value val)
{
    CAMLparam1(val);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_INT64(gv))
        caml_invalid_argument("g_value_get_int64: not an int64");
    CAMLreturn(caml_copy_int64(g_value_get_int64(gv)));
}

CAMLprim value ml_g_value_set_int64(value val, value v)
{
    CAMLparam2(val, v);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_INT64(gv))
        caml_invalid_argument("g_value_set_int64: not an int64 value");
    g_value_set_int64(gv, Int64_val(v));
    CAMLreturn(Val_unit);
}

/* --- GVariant --- */

CAMLprim value ml_g_value_get_variant(value val)
{
    CAMLparam1(val);
    CAMLlocal1(result);

    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_VARIANT(gv))
        caml_invalid_argument("g_value_get_variant: not a variant");

    GVariant *p = g_value_get_variant(gv);
    /* g_value_get_variant returns a borrowed pointer; ref to take ownership */
    if (p == NULL)
        caml_failwith("g_value_get_variant: NULL variant");
    result = Val_GVariant(g_variant_ref(p));

    CAMLreturn(result);
}

CAMLprim value ml_g_value_set_variant(value val, value v)
{
    CAMLparam2(val, v);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_VARIANT(gv))
        caml_invalid_argument("g_value_set_variant: not a variant value");
    /* transfer-none: GValue takes its own reference */
    g_value_set_variant(gv, GVariant_val(v));
    CAMLreturn(Val_unit);
}

/* --- enum (raw int round-trip) --- */

CAMLprim value ml_g_value_get_enum_int(value val)
{
    CAMLparam1(val);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_ENUM(gv))
        caml_invalid_argument("g_value_get_enum_int: not an enum");
    CAMLreturn(Val_int(g_value_get_enum(gv)));
}

CAMLprim value ml_g_value_set_enum_int(value val, value v)
{
    CAMLparam2(val, v);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_ENUM(gv))
        caml_invalid_argument("g_value_set_enum_int: not an enum");
    g_value_set_enum(gv, Int_val(v));
    CAMLreturn(Val_unit);
}

/* --- flags (raw int round-trip) --- */

CAMLprim value ml_g_value_get_flags_int(value val)
{
    CAMLparam1(val);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_FLAGS(gv))
        caml_invalid_argument("g_value_get_flags_int: not a flags value");
    CAMLreturn(Val_int((int)g_value_get_flags(gv)));
}

CAMLprim value ml_g_value_set_flags_int(value val, value v)
{
    CAMLparam2(val, v);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_FLAGS(gv))
        caml_invalid_argument("g_value_set_flags_int: not a flags value");
    g_value_set_flags(gv, (guint)Int_val(v));
    CAMLreturn(Val_unit);
}

/* --- boxed record bridge ---
 * get_boxed: copies the boxed value out of the GValue via g_boxed_copy and
 * wraps it in a gir_record custom block (ocgtk_gir_record_ops).  The
 * existing finalizer (finalize_gir_record in wrappers.c) dispatches on
 * G_TYPE_IS_BOXED and calls g_boxed_free, so the copy is freed correctly
 * when the OCaml block is collected.
 *
 * set_boxed: extracts the pointer from the gir_record custom block and
 * passes it to g_value_set_boxed (transfer-none; the GValue copies
 * internally via g_boxed_copy).
 */

/* GTK sometimes wraps signal parameters in a G_TYPE_VALUE container
   (a nested GValue). Unwrap it so we operate on the inner value. */
static const GValue *unwrap_nested_gvalue(const GValue *gv)
{
    if (G_VALUE_TYPE(gv) != G_TYPE_VALUE) return gv;
    const GValue *inner = g_value_get_boxed(gv);
    if (inner == NULL)
        caml_failwith("g_value_get_boxed: NULL inner GValue");
    return inner;
}

static const void *boxed_ptr_of_type(const GValue *gv, GType type)
{
    gv = unwrap_nested_gvalue(gv);
    if (!G_VALUE_HOLDS(gv, type)) {
        char msg[256];
        snprintf(msg, sizeof(msg), "expected a GValue of type %s, got %s",
            g_type_name(type),
            G_IS_VALUE(gv) ? G_VALUE_TYPE_NAME(gv) : "an empty one");
        caml_invalid_argument(msg);
    }
    return g_value_get_boxed(gv);
}

CAMLexport const void *ml_gvalue_boxed_ptr(value val, GType type)
{
    return boxed_ptr_of_type(GValue_val(val), type);
}

CAMLexport value ml_gvalue_of_boxed_ptr(GType type, const void *boxed)
{
    value result = ml_g_value_new();
    GValue *gv = GValue_val(result);
    g_value_init(gv, type);
    g_value_set_boxed(gv, boxed);
    return result;
}

CAMLprim value ml_g_value_get_boxed(value val)
{
    CAMLparam1(val);
    CAMLlocal1(result);

    const GValue *gv = unwrap_nested_gvalue(GValue_val(val));

    if (!G_VALUE_HOLDS_BOXED(gv))
        caml_invalid_argument("g_value_get_boxed: not a boxed value");

    void *p = g_value_get_boxed(gv);
    if (p == NULL)
        caml_failwith("g_value_get_boxed: NULL boxed pointer");

    /* Take an owned copy so OCaml controls the lifetime via gir_record_box */
    void *copy = g_boxed_copy(G_VALUE_TYPE(gv), p);
    result = ml_gir_record_val_ptr_with_type(G_VALUE_TYPE(gv), copy);

    CAMLreturn(result);
}

/* Wrap a borrowed const GValue* into an owned Gobject.Value.t by copying its
   contents.  The returned custom block uses ocgtk_gvalue_ops whose finalizer
   calls g_value_unset, so the copy is cleaned up correctly when OCaml GC
   collects the block.  Never call this with a NULL src — the caller (generated
   C stubs) guards with Val_option which handles NULL. */
value Val_GValue_copy(const GValue *src)
{
    CAMLparam0();
    CAMLlocal1(result);
    result = caml_alloc_custom(&ocgtk_gvalue_ops, sizeof(ml_gvalue), 0, 1);
    ml_gvalue *mlgv = (ml_gvalue *)Data_custom_val(result);
    memset(&mlgv->gvalue, 0, sizeof(GValue));
    g_value_init(&mlgv->gvalue, G_VALUE_TYPE(src));
    g_value_copy(src, &mlgv->gvalue);
    CAMLreturn(result);
}

CAMLprim value ml_g_value_set_boxed(value val, value v)
{
    CAMLparam2(val, v);
    GValue *gv = GValue_val(val);
    if (!G_VALUE_HOLDS_BOXED(gv))
        caml_invalid_argument("g_value_set_boxed: not a boxed value");

    /* g_value_set_boxed copies the pointer with the *GValue's* GType
       (g_boxed_copy), so a record of any other type would run a foreign
       copy function on the pointer — memory corruption, not a delayed
       leak. Reject before GLib sees it: the record's GType must be a
       registered boxed type and a subtype of the GValue's type. */
    GType rec_type = ml_gir_record_gtype_val(v);
    GType val_type = G_VALUE_TYPE(gv);
    if (rec_type == 0 || !G_TYPE_IS_BOXED(rec_type) ||
        !g_type_is_a(rec_type, val_type)) {
        char msg[256];
        snprintf(msg, sizeof(msg),
            "g_value_set_boxed: record GType '%s' is not a boxed subtype of GValue type '%s'",
            rec_type != 0 ? g_type_name(rec_type) : "(no registered GType)",
            g_type_name(val_type));
        caml_invalid_argument(msg);
    }

    /* transfer-none: GValue takes its own copy via g_boxed_copy internally */
    const void *ptr = ml_gir_record_ptr_val(v, "set_boxed");
    g_value_set_boxed(gv, ptr);
    CAMLreturn(Val_unit);
}

/* ==================================================================== */
/* Property Operations */
/* ==================================================================== */

/* Look up a property's pspec, raising Invalid_argument when the class has no
   such property — GLib's g_object_get/set_property would only emit a
   critical on stderr and leave the GValue untouched, so the caller would
   read the value as if the operation had succeeded. */
static GParamSpec *find_property_or_raise(GObject *gobj, const char *name)
{
    GParamSpec *pspec =
        g_object_class_find_property(G_OBJECT_GET_CLASS(gobj), name);
    if (pspec == NULL) {
        char msg[256];
        snprintf(msg, sizeof(msg), "object of type '%s' has no property named '%s'",
                 G_OBJECT_TYPE_NAME(gobj), name);
        caml_invalid_argument(msg);
    }
    return pspec;
}

CAMLprim value ml_g_object_get_property(value obj, value prop_name, value val)
{
    CAMLparam3(obj, prop_name, val);
    GObject *gobj = G_OBJECT(ml_gobject_ext_of_val(obj));
    GValue *gv = GValue_val(val);
    const char *name = String_val(prop_name);

    find_property_or_raise(gobj, name);
    g_object_get_property(gobj, name, gv);
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_object_set_property(value obj, value prop_name, value val)
{
    CAMLparam3(obj, prop_name, val);
    GObject *gobj = G_OBJECT(ml_gobject_ext_of_val(obj));
    GValue *gv = GValue_val(val);
    const char *name = String_val(prop_name);

    find_property_or_raise(gobj, name);
    g_object_set_property(gobj, name, gv);
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_object_get_property_type(value obj, value prop_name)
{
    CAMLparam2(obj, prop_name);
    GObject *gobj = G_OBJECT(ml_gobject_ext_of_val(obj));
    const char *name = String_val(prop_name);

    GParamSpec *pspec = g_object_class_find_property(
        G_OBJECT_GET_CLASS(gobj), name);

    if (pspec == NULL) {
        char msg[256];
        snprintf(msg, sizeof(msg), "Property '%s' not found", name);
        caml_invalid_argument(msg);
    }

    CAMLreturn(Val_long(pspec->value_type));
}

CAMLprim value ml_g_object_freeze_notify(value obj)
{
    CAMLparam1(obj);
    g_object_freeze_notify(G_OBJECT(ml_gobject_ext_of_val(obj)));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_object_thaw_notify(value obj)
{
    CAMLparam1(obj);
    g_object_thaw_notify(G_OBJECT(ml_gobject_ext_of_val(obj)));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_object_notify(value obj, value prop_name)
{
    CAMLparam2(obj, prop_name);
    g_object_notify(G_OBJECT(ml_gobject_ext_of_val(obj)), String_val(prop_name));
    CAMLreturn(Val_unit);
}

/* ==================================================================== */
/* Exception-escape observation flag (forward declaration) */
/* ==================================================================== */

int ml_closure_exception_flag = 0;

/* ==================================================================== */
/* Closure Support */
/* ==================================================================== */

/* GClosure integration with OCaml callbacks
 *
 * This implementation stores the OCaml closure value directly in the
 * GClosure->data field and registers it as a global root to protect it
 * from garbage collection. This is the standard approach used in lablgtk3.
 *
 * When the GClosure is destroyed, the invalidate notifier removes the
 * global root, allowing the OCaml closure to be collected.
 */

void finalise_gclosure(value v) {
    GClosure *closure = GClosure_val(v);
    g_closure_unref(closure);
}


struct custom_operations ocgtk_gclosure_ops = {
    "ocgtk.gclosure",
    finalise_gclosure,
    custom_compare_default,
    custom_hash_default,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default
};

/* Wrap GClosure with ref and sink */
static value Val_GClosure_sink(GClosure *closure)
{
    CAMLparam0();
    CAMLlocal1(ret);

    if (!closure) {
        caml_failwith("Val_GClosure_sink: NULL closure");
    }

    /* Ref and sink the closure */
    g_closure_ref(closure);
    g_closure_sink(closure);

    /* Create custom block WITHOUT finalizer */
    ret = caml_alloc_custom(&ocgtk_gclosure_ops, sizeof(GClosure*), 0, 1);
    GClosure_val(ret) = closure;

    CAMLreturn(ret);
}

/* Invalidate notifier - called when GLib destroys the closure
 * Removes the global root to allow the OCaml closure to be collected
 */
static void ml_closure_invalidate(gpointer data, GClosure *closure)
{
    /* closure->data contains the OCaml closure value */
    gboolean entered = ml_enter_callback();
    caml_remove_global_root((value*)&closure->data);
    ml_leave_callback(entered);
}

/* Marshaller that invokes OCaml callback.
 *
 * The argv record handed to the callback is a fully-owned OCaml snapshot of
 * the invocation: { result; nargs; args } where args is an OCaml array of
 * ml_gvalue custom blocks, each a deep copy of one param GValue. Raw C
 * pointers must never be stored in a scanned block field (Store_field): the
 * OCaml GC would misread the pointer as a heap value and chase it into the
 * C stack during any collection triggered inside the callback. Because
 * every field holds a well-formed value, argv stays valid after the callback
 * returns, even though the marshaller's borrowed param_values array is dead
 * by then, so callbacks may retain it freely.
 *
 * The args array has two more elements after the parameters:
 *
 * 1. A pointer to GLib's original parameters. The array itself only has copies,
 *    but some callbacks have to change the original. The pointer is stored in a
 *    block that the garbage collector doesn't look inside.
 * 2. A list of the records that ml_g_closure_borrow_record gave to the callback.
 *    Each one points to GLib's original record, not to a copy.
 *
 * GLib can free the originals once the callback has returned, and the callback
 * may have saved a record somewhere. So when it returns, we clear the pointer in
 * (1) and in every record in (2). Using them after that raises an exception
 * instead of reading freed memory. */
#define EXTRA_ARGS 2

typedef struct {
    const GValue *param_values;
} closure_emission;

#define Emission_val(v) ((closure_emission *)Data_abstract_val(v))

static value emission_of_args(value args)
{
    return Field(args, Wosize_val(args) - EXTRA_ARGS);
}

static mlsize_t borrowed_index(value args)
{
    return Wosize_val(args) - 1;
}

static void expire_borrowed_records(value args)
{
    mlsize_t index = borrowed_index(args);
    for (value list = Field(args, index); Is_block(list); list = Field(list, 1))
        ml_gir_record_expire(Field(list, 0));
    Store_field(args, index, Val_emptylist);
}

/* The index [pos] of a parameter in the args array */
static int arg_index(value args, value pos, const char *error)
{
    int index = Int_val(pos);
    if (index < 0 || index >= (int)Wosize_val(args) - EXTRA_ARGS)
        caml_invalid_argument(error);
    return index;
}

CAMLexport void ml_log_exception(const char *source, value exn)
{
    CAMLparam1(exn);
    CAMLlocal1(message);
    const value *to_string = caml_named_value("Printexc.to_string");

    if (to_string == NULL) {
        g_warning("OCaml %s exception (Printexc.to_string not registered)", source);
        CAMLreturn0;
    }
    message = caml_callback_exn(*to_string, exn);
    if (Is_exception_result(message)) {
        message = Val_unit;
        g_warning("OCaml %s exception (could not format)", source);
    } else {
        g_warning("OCaml %s exception: %s", source, String_val(message));
    }
    CAMLreturn0;
}

static void call_ocaml_closure(GClosure *closure,
                               GValue *return_value,
                               guint n_params,
                               const GValue *param_values)
{
    CAMLparam0();
    CAMLlocal5(argv_val, result_val, callback_val, result, exn);
    CAMLlocal2(args_val, emission);

    /* Get the OCaml callback directly from closure->data */
    callback_val = (value)closure->data;

    /* Create argv record: { result; nargs; args } */
    argv_val = caml_alloc(3, 0);

    /* Wrap return_value - create an ml_gvalue wrapper */
    result_val = ml_g_value_new();
    ml_gvalue *mlgv = (ml_gvalue *)Data_custom_val(result_val);

    if (return_value != NULL && G_IS_VALUE(return_value)) {
        /* Properly initialize and deep copy the GValue */
        g_value_init(&mlgv->gvalue, G_VALUE_TYPE(return_value));
        g_value_copy(return_value, &mlgv->gvalue);
    }
    Store_field(argv_val, 0, result_val);

    /* nargs */
    Store_field(argv_val, 1, Val_int(n_params));

    /* args - deep copies of all params, owned by OCaml. Copying is eager so
       no borrowed GLib pointer ever outlives the marshal call. */
    args_val = caml_alloc(n_params + EXTRA_ARGS, 0);
    for (guint i = 0; i < n_params; i++) {
        value param_copy = ml_g_value_new();
        ml_gvalue *copy_gv = (ml_gvalue *)Data_custom_val(param_copy);
        g_value_init(&copy_gv->gvalue, G_VALUE_TYPE(&param_values[i]));
        g_value_copy(&param_values[i], &copy_gv->gvalue);
        Store_field(args_val, i, param_copy);
    }
    emission = caml_alloc(
        (sizeof(closure_emission) + sizeof(value) - 1) / sizeof(value),
        Abstract_tag);
    Emission_val(emission)->param_values = param_values;
    Store_field(args_val, n_params, emission);
    Store_field(args_val, n_params + 1, Val_emptylist);
    Store_field(argv_val, 2, args_val);

    /* Call OCaml callback with exception handling */
    result = caml_callback_exn(callback_val, argv_val);
    Emission_val(emission)->param_values = NULL;
    expire_borrowed_records(args_val);

    /* Check for exceptions */
    if (Is_exception_result(result)) {
        exn = Extract_exception(result);
        /* The garbage collector looks at [result] whenever it runs, and it can
           run during the calls below. What a failed callback returns isn't a
           normal OCaml value and could crash it, so replace it first. */
        result = Val_unit;
        ml_closure_exception_flag = 1;
        ml_log_exception("closure", exn);
    }

    /* Copy result back if needed */
    if (return_value != NULL && G_IS_VALUE(return_value)) {
        ml_gvalue *result_mlgv = (ml_gvalue *)Data_custom_val(result_val);
        if (G_IS_VALUE(&result_mlgv->gvalue)) {
            g_value_copy(&result_mlgv->gvalue, return_value);
        }
    }

    CAMLreturn0;
}

/* GLib emits some signals on threads of its own, such as
 * GDBusInterfaceSkeleton::g-authorize-method. OCaml doesn't know these threads,
 * so OCaml code can't run on them. The main loop makes the call instead, while
 * the thread waits for it. This also means that every handler runs on the thread
 * that GTK works on. */
typedef struct {
    GClosure *closure;
    GValue *return_value;
    guint n_params;
    const GValue *param_values;
    gboolean done;
} waiting_call;

static GMutex waiting_lock;
static GCond waiting_cond;

static gboolean make_waiting_call(gpointer data)
{
    waiting_call *call = data;
    gboolean entered = ml_enter_callback();
    call_ocaml_closure(call->closure, call->return_value, call->n_params,
                       call->param_values);
    ml_leave_callback(entered);
    /* [call] is on the stack of the waiting thread, so it is gone after this. */
    g_mutex_lock(&waiting_lock);
    call->done = TRUE;
    g_cond_broadcast(&waiting_cond);
    g_mutex_unlock(&waiting_lock);
    return G_SOURCE_REMOVE;
}

/* Before OCaml 5, there is no way to ask. */
static gboolean can_run_ocaml(void)
{
#if OCAML_VERSION >= 50000
    return Caml_state_opt != NULL;
#else
    return TRUE;
#endif
}

static void ml_closure_marshal(GClosure *closure,
                                 GValue *return_value,
                                 guint n_params,
                                 const GValue *param_values,
                                 gpointer invocation_hint,
                                 gpointer marshal_data)
{
    (void)invocation_hint;
    (void)marshal_data;
    /* This has to come first. Otherwise the thread that runs the main loop could
     * pass the call on to itself, and wait for ever. */
    gboolean entered = ml_enter_callback();
    if (can_run_ocaml()) {
        call_ocaml_closure(closure, return_value, n_params, param_values);
        ml_leave_callback(entered);
        return;
    }
    waiting_call call = { closure, return_value, n_params, param_values, FALSE };
    /* g_main_context_invoke would make the call on this thread if no main loop
     * is running at the moment. */
    g_idle_add_full(G_PRIORITY_DEFAULT, make_waiting_call, &call, NULL);
    g_mutex_lock(&waiting_lock);
    while (!call.done) g_cond_wait(&waiting_cond, &waiting_lock);
    g_mutex_unlock(&waiting_lock);
}

CAMLprim value ml_g_closure_new(value callback_val)
{
    CAMLparam1(callback_val);

    /* Create GClosure with the OCaml closure as data
     * The closure value is stored directly in closure->data
     */
    GClosure *closure = g_closure_new_simple(sizeof(GClosure), (gpointer)callback_val);

    /* Register the OCaml value as a global root to protect it from GC
     * This is required because closure->data is C-allocated memory
     */
    caml_register_global_root((value*)&closure->data);

    /* Set up invalidate notifier to remove global root when closure is destroyed */
    g_closure_add_invalidate_notifier(closure, NULL, ml_closure_invalidate);

    /* Set up marshaller */
    g_closure_set_marshal(closure, ml_closure_marshal);

    /* Wrap with custom block */
    CAMLreturn(Val_GClosure_sink(closure));
}

/* Access closure arguments.
 * The argv record is a fully-owned snapshot (see ml_closure_marshal), so
 * these accessors are safe whenever the callback retained the argv —
 * including after the invocation has returned. */
CAMLprim value ml_g_closure_get_arg(value argv_val, value pos)
{
    CAMLparam2(argv_val, pos);
    value args_val = Field(argv_val, 2);
    int index =
        arg_index(args_val, pos, "closure_get_arg: index out of bounds");

    CAMLreturn(Field(args_val, index));
}

/* GLib's original parameter, not our copy of it. Raises Failure once the
 * callback has returned, because GLib may have freed the original by then. */
static const GValue *emitted_arg(value argv, value pos)
{
    value args = Field(argv, 2);
    int index =
        arg_index(args, pos, "closure argument: index out of bounds");
    const GValue *param_values = Emission_val(emission_of_args(args))->param_values;

    if (param_values == NULL)
        caml_failwith("closure argument: the signal handler has returned");
    return &param_values[index];
}

CAMLexport void *ml_closure_boxed_arg(value argv, value pos, GType type)
{
    void *boxed = (void *)boxed_ptr_of_type(emitted_arg(argv, pos), type);
    if (boxed == NULL)
        caml_failwith("closure argument: NULL boxed pointer");
    return boxed;
}

CAMLprim value ml_g_closure_borrow_record(value argv, value pos)
{
    CAMLparam2(argv, pos);
    CAMLlocal2(record, borrowed);

    const GValue *gv = unwrap_nested_gvalue(emitted_arg(argv, pos));
    if (!G_VALUE_HOLDS_BOXED(gv))
        caml_invalid_argument("closure argument: not a boxed value");
    void *ptr = ml_closure_boxed_arg(argv, pos, G_VALUE_TYPE(gv));

    record = ml_gir_record_val_borrowed(G_VALUE_TYPE(gv), ptr);
    borrowed = caml_alloc(2, Tag_cons);
    value args = Field(argv, 2);
    Store_field(borrowed, 0, record);
    Store_field(borrowed, 1, Field(args, borrowed_index(args)));
    Store_field(args, borrowed_index(args), borrowed);
    CAMLreturn(record);
}

CAMLprim value ml_g_closure_get_result(value argv_val)
{
    CAMLparam1(argv_val);
    CAMLreturn(Field(argv_val, 0));
}

CAMLprim value ml_g_closure_get_result_type(value argv_val)
{
    CAMLparam1(argv_val);
    GValue *gv = GValue_val(Field(argv_val, 0));
    CAMLreturn(Val_long(G_VALUE_TYPE(gv)));
}

CAMLprim value ml_g_closure_get_arg_type(value argv_val, value pos)
{
    CAMLparam2(argv_val, pos);
    value args_val = Field(argv_val, 2);
    int index =
        arg_index(args_val, pos, "closure_get_arg_type: index out of bounds");

    GValue *gv = GValue_val(Field(args_val, index));
    CAMLreturn(Val_long(G_VALUE_TYPE(gv)));
}

CAMLprim value ml_g_closure_set_result(value argv_val, value new_result)
{
    CAMLparam2(argv_val, new_result);
    GValue *result_gv = GValue_val(Field(argv_val, 0));
    GValue *new_gv = GValue_val(new_result);

    if (G_IS_VALUE(result_gv) && G_IS_VALUE(new_gv)) {
        g_value_copy(new_gv, result_gv);
    }

    CAMLreturn(Val_unit);
}

/* ==================================================================== */
/* Signal Operations */
/* ==================================================================== */

CAMLprim value ml_g_signal_connect_closure(value obj, value signal_name,
                                            value closure, value after)
{
    CAMLparam4(obj, signal_name, closure, after);
    GObject *gobj = G_OBJECT(ml_gobject_ext_of_val(obj));
    GClosure *gclosure = GClosure_val(closure);
    const char *name = String_val(signal_name);
    gboolean after_flag = Bool_val(after);

    gulong handler_id = g_signal_connect_closure(gobj, name, gclosure, after_flag);

    CAMLreturn(Val_long(handler_id));
}

CAMLprim value ml_g_signal_handler_disconnect(value obj, value handler_id)
{
    CAMLparam2(obj, handler_id);
    g_signal_handler_disconnect(G_OBJECT(ml_gobject_ext_of_val(obj)), Long_val(handler_id));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_signal_handler_block(value obj, value handler_id)
{
    CAMLparam2(obj, handler_id);
    g_signal_handler_block(G_OBJECT(ml_gobject_ext_of_val(obj)), Long_val(handler_id));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_signal_handler_unblock(value obj, value handler_id)
{
    CAMLparam2(obj, handler_id);
    g_signal_handler_unblock(G_OBJECT(ml_gobject_ext_of_val(obj)), Long_val(handler_id));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_signal_handler_is_connected(value obj, value handler_id)
{
    CAMLparam2(obj, handler_id);
    gboolean connected = g_signal_handler_is_connected(
        G_OBJECT(ml_gobject_ext_of_val(obj)), Long_val(handler_id));
    CAMLreturn(Val_bool(connected));
}

CAMLprim value ml_g_signal_emit_by_name(value obj, value signal_name)
{
    CAMLparam2(obj, signal_name);
    g_signal_emit_by_name(G_OBJECT(ml_gobject_ext_of_val(obj)), String_val(signal_name));
    CAMLreturn(Val_unit);
}

/* ==================================================================== */
/* Object Creation */
/* ==================================================================== */

CAMLprim value ml_g_object_new(value type)
{
    CAMLparam1(type);
    GObject *obj;

    obj = g_object_new(Long_val(type), NULL);
    if (obj == NULL)
        caml_failwith("g_object_new: failed to create object");

    CAMLreturn(ml_gobject_val_of_ext(obj));
}
