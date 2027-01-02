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

#include <string.h>
#include <stdio.h>
#include <stdint.h>
#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <glib.h>

#include "wrappers.h"
#include "value_kinds.h"

/* ==================================================================== */
/* Releasing objects after garbage collection                           */
/* ==================================================================== */

/* Releasing the last reference to an object runs its signal handlers, which can
 * be OCaml code. A finalizer can't do that, for two reasons. It runs during
 * garbage collection, when OCaml code must not run. It can also run on any
 * domain, but GTK only works on one thread. So finalizers add the value to this
 * queue, and it is released later on the right thread. */
typedef struct pending_release {
    GValue value; /* owns the object reference or the boxed record */
    struct pending_release *next;
} pending_release;

static GMutex pending_lock;
static pending_release *pending_first = NULL;
static pending_release *pending_last = NULL;
static gboolean pending_scheduled = FALSE;
/* The thread that may release values. Owns a reference, so that a later thread
 * can't get the same address. */
static GThread *release_thread = NULL;

static void release_on_this_thread(void) {
    GThread *thread = g_thread_self();
    g_mutex_lock(&pending_lock);
    if (release_thread != thread) {
        if (release_thread != NULL) g_thread_unref(release_thread);
        release_thread = g_thread_ref(thread);
    }
    g_mutex_unlock(&pending_lock);
}

static gboolean is_release_thread(void) {
    GThread *thread = g_thread_self();
    g_mutex_lock(&pending_lock);
    gboolean result = release_thread == thread;
    g_mutex_unlock(&pending_lock);
    return result;
}

/* Releases values in the order they were queued, because a record has to be freed
 * before the object it points into. Signal handlers that run here can cause more
 * values to be queued. Those are released by the next call. */
static void release_pending(void) {
    g_mutex_lock(&pending_lock);
    pending_release *pending = pending_first;
    pending_first = pending_last = NULL;
    g_mutex_unlock(&pending_lock);

    while (pending != NULL) {
        pending_release *next = pending->next;
        g_value_unset(&pending->value);
        g_free(pending);
        pending = next;
    }
}

static gboolean release_in_main_loop(gpointer data) {
    (void)data;
    release_on_this_thread();
    g_mutex_lock(&pending_lock);
    pending_scheduled = FALSE;
    g_mutex_unlock(&pending_lock);
    release_pending();
    return G_SOURCE_REMOVE;
}

static void schedule_release(void) {
    g_mutex_lock(&pending_lock);
    gboolean schedule = !pending_scheduled;
    pending_scheduled = TRUE;
    g_mutex_unlock(&pending_lock);

    /* A lower priority would never get its turn in a main loop that always has
     * something to do. */
    if (schedule)
        g_idle_add_full(G_PRIORITY_DEFAULT, release_in_main_loop, NULL, NULL);
}

/* True for types such as numbers, strings and variants. Unsetting a GValue of
 * such a type can't release an object, so no signal handler can run, and a
 * finalizer can do it directly. */
static gboolean is_plain_value(GType type) {
    GType fundamental = G_TYPE_FUNDAMENTAL(type);
    return type == 0 || fundamental == G_TYPE_PARAM ||
           fundamental == G_TYPE_VARIANT ||
           (fundamental >= G_TYPE_CHAR && fundamental <= G_TYPE_POINTER);
}

CAMLexport void ml_release_later(GValue *value) {
    if (is_plain_value(G_VALUE_TYPE(value))) {
        g_value_unset(value);
        return;
    }
    pending_release *pending = g_new(pending_release, 1);
    pending->value = *value;
    pending->next = NULL;

    g_mutex_lock(&pending_lock);
    if (pending_last == NULL) pending_first = pending;
    else pending_last->next = pending;
    pending_last = pending;
    g_mutex_unlock(&pending_lock);
    schedule_release();
}

static void release_pointer_later(GType type, gpointer pointer) {
    GValue value = G_VALUE_INIT;
    g_value_init(&value, type);
    value.data[0].v_pointer = pointer;
    ml_release_later(&value);
}

static void release_object_later(gpointer object) {
    release_pointer_later(G_TYPE_FROM_INSTANCE(object), object);
}

CAMLprim value ml_release_collected(value unit) {
    CAMLparam1(unit);
    release_pending();
    CAMLreturn(Val_unit);
}

CAMLprim value ml_release_on_this_thread(value unit) {
    release_on_this_thread();
    /* Even with an empty queue, this records which thread runs the main loop. A
     * GtkApplication initialises GTK there without calling Main.init. */
    schedule_release();
    return unit;
}

/* Called at the end of every major collection, for programs that don't run a main
 * loop. While a main loop runs, the loop releases the values, even if this thread
 * is the one that runs it. Otherwise signal handlers would interrupt the
 * callback that started the collection. */
CAMLprim value ml_release_alarm(value unit) {
    CAMLparam1(unit);
    if (is_release_thread() && !g_main_context_is_owner(NULL) &&
        g_main_context_acquire(NULL)) {
        release_pending();
        g_main_context_release(NULL);
    }
    CAMLreturn(Val_unit);
}

/* ==================================================================== */
/* GIR record helpers                                                   */
/* ==================================================================== */

/* Custom-block payload: GType captured at allocation time + boxed pointer.
 * type == 0 means "no registered GType" — the finalizer falls back to
 * g_free, preserving the historical behaviour for plain (non-boxed)
 * records. When type is set and registered as a boxed type, the
 * finalizer dispatches to the type's free function so per-type destructors run
 * (e.g. gtk_tree_path_free, not g_free). */
typedef struct {
    GType type;
    void *ptr;
    gboolean owned; /* FALSE when C or [owner] keeps the record */
    ocgtk_owner *owner; /* what has to outlive the record, or NULL */
} gir_record_box;

struct ocgtk_owner {
    gint ref_count;
    /* How to free [ptr]: G_TYPE_OBJECT for an instance of any class, the GType
     * of a boxed record, or 0 for memory from g_malloc. */
    GType type;
    void *ptr;
    ocgtk_owner *next; /* what [ptr] itself points into, or NULL */
};

/* GtkExpression, GskRenderNode and GdkEvent are reference counted, but they
 * don't inherit from GObject, so g_object_ref doesn't work on them. Each has its
 * own ref function in a library that ocglib doesn't link to. Storing an instance
 * in a GValue calls the right one, and unsetting the GValue calls the matching
 * unref function. */
CAMLexport gpointer ml_object_ref(gpointer object) {
    if (G_IS_OBJECT(object)) return g_object_ref(object);
    GValue reference = G_VALUE_INIT;
    g_value_init(&reference, G_TYPE_FROM_INSTANCE(object));
    g_value_set_instance(&reference, object);
    /* [reference] isn't unset, because that would release the new reference. */
    return object;
}

CAMLexport gpointer ml_object_ref_sink(gpointer object) {
    return G_IS_OBJECT(object) ? g_object_ref_sink(object)
                               : ml_object_ref(object);
}

CAMLexport gpointer ml_object_ref_of_val(value v) {
    return ml_object_ref((gpointer)ml_gobject_ext_of_val(v));
}

static ocgtk_owner *owner_ref(ocgtk_owner *owner) {
    if (owner != NULL) g_atomic_int_inc(&owner->ref_count);
    return owner;
}

static void owner_unref(ocgtk_owner *owner) {
    while (owner != NULL && g_atomic_int_dec_and_test(&owner->ref_count)) {
        ocgtk_owner *next = owner->next;
        if (owner->type == 0) g_free(owner->ptr);
        else if (G_TYPE_IS_BOXED(owner->type))
            release_pointer_later(owner->type, owner->ptr);
        else release_object_later(owner->ptr);
        g_free(owner);
        owner = next;
    }
}

static void finalize_gir_record(value v) {
    gir_record_box *box = (gir_record_box*)Data_custom_val(v);
    if (box->ptr != NULL && box->owned) {
        if (box->type != 0 && G_TYPE_IS_BOXED(box->type)) {
            release_pointer_later(box->type, box->ptr);
        } else {
            g_free(box->ptr);
        }
    }
    owner_unref(box->owner);
}

struct custom_operations ocgtk_gir_record_ops = {
    "ocgtk.gir_record",
    finalize_gir_record,
    custom_compare_default,
    custom_hash_default,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default
};

static value alloc_gir_record(GType type, const void *src, gboolean owned) {
    CAMLparam0();
    CAMLlocal1(v);

    if (src == NULL) caml_failwith("alloc_gir_record: NULL source");

    v = caml_alloc_custom(&ocgtk_gir_record_ops, sizeof(gir_record_box), 0, 1);
    gir_record_box *box = (gir_record_box*)Data_custom_val(v);
    box->type = type;
    box->ptr = (void*)src;
    box->owned = owned;
    box->owner = NULL;

    CAMLreturn(v);
}

CAMLexport value ml_gir_record_val_ptr_with_type(GType type, const void *src) {
    return alloc_gir_record(type, src, TRUE);
}

CAMLexport value ml_gir_record_val_static(const void *src) {
    return alloc_gir_record(0, src, FALSE);
}

/* g_memdup2 needs GLib 2.68. */
CAMLexport void *ml_gir_record_dup(const void *src, size_t size) {
    void *copy = g_malloc(size);
    memcpy(copy, src, size);
    return copy;
}

CAMLexport value ml_gir_record_val_ptr(const void *src) {
    return ml_gir_record_val_ptr_with_type(0, src);
}

/* The box of a record. Raises Failure for anything else. That includes None,
 * which converters make from NULL: a method can return NULL even if the GIR, and
 * so its type in OCaml, says that it doesn't. */
static const gir_record_box *gir_record_box_val(value v, const char *function,
                                                const char *type_name) {
    if (Is_block(v) && Tag_val(v) == Custom_tag &&
        Custom_ops_val(v) == &ocgtk_gir_record_ops) {
        const gir_record_box *box = (const gir_record_box *)Data_custom_val(v);
        if (box->ptr == NULL)
            caml_failwith("this record was only valid until its signal handler "
                          "returned; copy it to keep it");
        return box;
    }

    const char *actual = "non-custom block";
    if (Is_long(v)) actual = "None (C returned NULL)";
    else if (Tag_val(v) == Custom_tag) actual = Custom_ops_val(v)->identifier;

    char msg[256];
    snprintf(msg, sizeof(msg),
        "%s: expected gir_record custom block for %s, got %s",
        function, type_name, actual);
    caml_failwith(msg);
}

CAMLexport const void *ml_gir_record_ptr_val(value v, const char *type_name) {
    return gir_record_box_val(v, "ml_gir_record_ptr_val", type_name)->ptr;
}

CAMLexport GType ml_gir_record_gtype_val(value v) {
    return gir_record_box_val(v, "ml_gir_record_gtype_val", "any record")->type;
}

value ml_gir_record_val_borrowed(GType type, void *ptr) {
    return alloc_gir_record(type, ptr, FALSE);
}

void ml_gir_record_expire(value v) {
    ((gir_record_box *)Data_custom_val(v))->ptr = NULL;
}

/* ==================================================================== */
/* Records that point into another value                                */
/* ==================================================================== */

static ocgtk_owner *new_owner(GType type, void *ptr, ocgtk_owner *next) {
    ocgtk_owner *owner = g_new(ocgtk_owner, 1);
    owner->ref_count = 1;
    owner->type = type;
    owner->ptr = ptr;
    owner->next = next;
    return owner;
}

static gir_record_box *boxed_record_box(value v, const char *function) {
    gir_record_box *box =
        (gir_record_box *)gir_record_box_val(v, function, "a boxed record");
    if (!G_TYPE_IS_BOXED(box->type))
        caml_failwith("expected a boxed record");
    return box;
}

CAMLexport ocgtk_owner *ml_owner_of_value(value v) {
    if (Is_block(v) && Tag_val(v) == Custom_tag &&
        Custom_ops_val(v) == &ocgtk_gobject_ops)
        return new_owner(G_TYPE_OBJECT, ml_object_ref_of_val(v), NULL);

    /* The first time, the block hands its record over to an owner, and only
     * holds on to that from then on. */
    gir_record_box *box = boxed_record_box(v, "ml_owner_of_value");
    if (box->owned) {
        box->owner = new_owner(box->type, box->ptr, box->owner);
        box->owned = FALSE;
    }
    /* C still owns this record and may free it while the result is in use, so
       keep a copy of it instead. */
    if (box->owner == NULL || box->owner->ptr != box->ptr)
        return ml_owner_of_copy(v);
    return owner_ref(box->owner);
}

CAMLexport ocgtk_owner *ml_owner_of_copy(value v) {
    if (Is_block(v) && Tag_val(v) == String_tag)
        return new_owner(0,
            ml_gir_record_dup(String_val(v), caml_string_length(v) + 1), NULL);

    gir_record_box *box = boxed_record_box(v, "ml_owner_of_copy");
    return new_owner(box->type, g_boxed_copy(box->type, box->ptr),
                     owner_ref(box->owner));
}

CAMLexport void *ml_owner_ptr(const ocgtk_owner *owner) {
    return owner->ptr;
}

static void set_owner(value v, ocgtk_owner *owner) {
    while (Is_block(v)) {
        if (Tag_val(v) == Custom_tag) {
            if (Custom_ops_val(v) != &ocgtk_gir_record_ops) return;
            gir_record_box *box = (gir_record_box *)Data_custom_val(v);
            if (box->owner == NULL) box->owner = owner_ref(owner);
            return;
        }
        /* An option, a list, an array or a tuple. The loop follows the last
         * field, so that a long list needs no stack. */
        mlsize_t size = Wosize_val(v);
        if (Tag_val(v) != 0 || size == 0) return;
        for (mlsize_t i = 0; i < size - 1; i++) set_owner(Field(v, i), owner);
        v = Field(v, size - 1);
    }
}

CAMLexport value ml_hold_owner(value result, ocgtk_owner *owner) {
    set_owner(result, owner);
    owner_unref(owner);
    return result;
}

CAMLexport value ml_keep_object(value record, gpointer object) {
    if (object == NULL) return record;
    return ml_hold_owner(record,
                         new_owner(G_TYPE_OBJECT, ml_object_ref(object), NULL));
}

CAMLexport void ml_share_kept_object(value record, value source,
                                     gpointer (*kept_object)(gconstpointer)) {
    gir_record_box *box = boxed_record_box(record, "ml_share_kept_object");
    const gir_record_box *source_box =
        boxed_record_box(source, "ml_share_kept_object");
    ocgtk_owner *owner = owner_ref(source_box->owner);
    if (owner == NULL) {
        gpointer object = kept_object(source_box->ptr);
        if (object != NULL)
            owner = new_owner(G_TYPE_OBJECT, ml_object_ref(object), NULL);
    }
    owner_unref(box->owner);
    box->owner = owner;
}

/* ==================================================================== */
/* Value records                                                        */
/* ==================================================================== */

CAMLexport gint64 ml_int_in_range(value v, gint64 min, gint64 max,
                                  const char *field) {
    gint64 n = Long_val(v);
    if (n < min || n > max) {
        char msg[256];
        g_snprintf(msg, sizeof(msg),
            "%s: %" G_GINT64_FORMAT " is not between %" G_GINT64_FORMAT
            " and %" G_GINT64_FORMAT, field, n, min, max);
        caml_invalid_argument(msg);
    }
    return n;
}

CAMLexport void ml_check_array_length(value array, mlsize_t length,
                                      const char *field) {
    if (caml_array_length(array) != length) {
        char msg[256];
        g_snprintf(msg, sizeof(msg), "%s: expected %lu elements, got %lu", field,
            (unsigned long)length, (unsigned long)caml_array_length(array));
        caml_invalid_argument(msg);
    }
}

CAMLexport void ml_check_non_null(const void *ptr, const char *field) {
    if (ptr == NULL) ml_raise_null_record(field);
}

CAMLexport value ml_array_of_strv(char **strv) {
    if (strv == NULL) return Atom(0);
    return caml_copy_string_array((const char **)strv);
}

CAMLexport char **ml_strv_of_array(value array) {
    mlsize_t length = Wosize_val(array);
    if (length == 0) return NULL;
    char **strv = g_new0(char *, length + 1);
    for (mlsize_t i = 0; i < length; i++)
        strv[i] = g_strdup(String_val(Field(array, i)));
    return strv;
}

CAMLexport value ml_check_constructed(value record, const char *constructor) {
    if (record == Val_none) {
        char msg[256];
        g_snprintf(msg, sizeof(msg), "%s returned NULL", constructor);
        caml_failwith(msg);
    }
    return record;
}

CAMLexport void ml_raise_null_record(const char *record) {
    char msg[256];
    g_snprintf(msg, sizeof(msg), "%s: unexpected NULL", record);
    caml_failwith(msg);
}

/* ==================================================================== */
/* GObject helpers with automatic reference counting                    */
/* ==================================================================== */

static void finalize_gobject(value v) {
    void *ptr = *((void**)Data_custom_val(v));
    if (ptr != NULL) release_object_later(ptr);
}

/* Pointer-identity compare for Gobject custom blocks. Two values compare
 * equal iff they wrap the same underlying GObject pointer. Returning the
 * sign of an unsigned uintptr_t subtraction would be UB; instead compare
 * directly and yield -1 / 0 / 1. */
static int compare_gobject(value a, value b) {
    uintptr_t pa = (uintptr_t)*((void**)Data_custom_val(a));
    uintptr_t pb = (uintptr_t)*((void**)Data_custom_val(b));
    if (pa == pb) return 0;
    return (pa < pb) ? -1 : 1;
}

/* Hash function: derive a stable hash from the pointer value. Wide
 * pointers are folded into intnat by XOR of high/low halves on 64-bit
 * platforms; on 32-bit the cast is lossless. */
static intnat hash_gobject(value v) {
    uintptr_t p = (uintptr_t)*((void**)Data_custom_val(v));
#if UINTPTR_MAX > 0xFFFFFFFFu
    return (intnat)((p ^ (p >> 32)) & 0x7FFFFFFFu);
#else
    return (intnat)(p & 0x7FFFFFFFu);
#endif
}

struct custom_operations ocgtk_gobject_ops = {
    "ocgtk.gobject",
    finalize_gobject,
    compare_gobject,
    hash_gobject,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default
};

/* Pointer-identity equality between two Gobject.obj custom blocks.
 * Distinct from [Stdlib.(=)] only in being explicit about identity
 * semantics — both now agree because compare_gobject is installed,
 * but [same] documents the intent at the call site. */
CAMLprim value ml_gobject_same(value a, value b) {
    CAMLparam2(a, b);
    if (Tag_val(a) != Custom_tag || Custom_ops_val(a) != &ocgtk_gobject_ops)
        caml_invalid_argument("ml_gobject_same: not a GObject custom block");
    if (Tag_val(b) != Custom_tag || Custom_ops_val(b) != &ocgtk_gobject_ops)
        caml_invalid_argument("ml_gobject_same: not a GObject custom block");
    void *pa = *((void**)Data_custom_val(a));
    void *pb = *((void**)Data_custom_val(b));
    CAMLreturn(Val_bool(pa == pb));
}

CAMLexport value ml_gobject_val_of_ext(const void *gobject) {
    CAMLparam0();
    CAMLlocal1(v);

    if (gobject == NULL) {
        caml_failwith("ml_gobject_val_of_ext: NULL GObject");
    }

    /* Just wrap the pointer in a custom block with finalizer.
       Caller is responsible for managing refcount based on transfer-ownership. */
    v = caml_alloc_custom(&ocgtk_gobject_ops, sizeof(void*), 0, 1);
    *((void**)Data_custom_val(v)) = (void*)gobject;

    CAMLreturn(v);
}

CAMLexport const void* ml_gobject_ext_of_val(value val) {
    CAMLparam1(val);
    CAMLreturnT(const void*, *((const void**)Data_custom_val(val)));
}

CAMLexport value ml_gobject_val_of_ext_option(const void *gobject) {
    CAMLparam0();
    CAMLlocal1(some);

    if (gobject == NULL) {
        CAMLreturn(Val_none);
    }

    some = caml_alloc(1, 0);
    Store_field(some, 0, ml_gobject_val_of_ext(gobject));
    CAMLreturn(some);
}

/* ========================================================================= */
/* Error Handling - Result type support for GError                          */
/* ========================================================================= */

/* Construct an Ok result value */
value Res_Ok(value v) {
    CAMLparam1(v);
    CAMLlocal1(result);
    result = caml_alloc(1, 0);  /* Ok is tag 0 */
    Store_field(result, 0, v);
    CAMLreturn(result);
}

/* Construct an Error result value */
value Res_Error(value v) {
    CAMLparam1(v);
    CAMLlocal1(result);
    result = caml_alloc(1, 1);  /* Error is tag 1 */
    Store_field(result, 0, v);
    CAMLreturn(result);
}

/* ==================================================================== */
/* Value-kinds registry classifier                                      */
/* ==================================================================== */

/* Returns the kind of an arbitrary OCaml value.
 * Fast path: Is_long for immediates. Custom blocks dispatch by ops-pointer
 * identity against the seven registered structs. Any other heap block
 * returns OCGTK_KIND_OPAQUE_BLOCK. Safe to call on any value. */
CAMLprim value caml_ocgtk_classify(value v)
{
    CAMLparam1(v);
    CAMLreturn(Val_int((int)ocgtk_classify(v)));
}

ocgtk_kind ocgtk_classify(value v)
{
    if (Is_long(v))
        return OCGTK_KIND_INT;

    if (Is_block(v) && Tag_val(v) == Custom_tag) {
        const struct custom_operations *ops = Custom_ops_val(v);
        if (ops == &ocgtk_gobject_ops)       return OCGTK_KIND_GOBJECT;
        if (ops == &ocgtk_gir_record_ops)    return OCGTK_KIND_GIR_RECORD;
        if (ops == &ocgtk_gvariant_ops)      return OCGTK_KIND_GVARIANT;
        if (ops == &ocgtk_gvariant_type_ops) return OCGTK_KIND_GVARIANT_TYPE;
        if (ops == &ocgtk_gbytes_ops)        return OCGTK_KIND_GBYTES;
        if (ops == &ocgtk_gvalue_ops)        return OCGTK_KIND_GVALUE;
        if (ops == &ocgtk_gclosure_ops)      return OCGTK_KIND_GCLOSURE;
    }

    return OCGTK_KIND_OPAQUE_BLOCK;
}

/* ==================================================================== */
/* GError custom block                                                  */
/* ==================================================================== */

static void finalize_gerror(value v) {
    GError *err = GError_val(v);
    if (err != NULL) g_error_free(err);
}

struct custom_operations ocgtk_gerror_ops = {
    "ocgtk.gerror",
    finalize_gerror,
    custom_compare_default,
    custom_hash_default,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default
};

value GError_adopt_to_ml(GError *error) {
    if (error == NULL)
        caml_failwith("GError_adopt_to_ml: NULL error");

    value v = caml_alloc_custom(&ocgtk_gerror_ops, sizeof(GError*), 0, 1);
    *((GError**)Data_custom_val(v)) = error;
    return v;
}

/* Val_GError: copy a GError into a custom block that owns the copy. */
value Val_GError(const GError *error) {
    if (error == NULL)
        caml_failwith("Val_GError: NULL error");

    return GError_adopt_to_ml(g_error_copy(error));
}

CAMLprim value ml_gerror_message(value v) {
    CAMLparam1(v);
    GError *err = GError_val(v);
    CAMLreturn(caml_copy_string(err->message ? err->message : ""));
}

CAMLprim value ml_gerror_code(value v) {
    return Val_int(GError_val(v)->code);
}

CAMLprim value ml_gerror_domain(value v) {
    return Val_int(GError_val(v)->domain);
}
