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

#ifndef _gtk4_wrappers_
#define _gtk4_wrappers_

#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/custom.h>

#include <string.h>
#include <glib.h>
#include <glib-object.h>

/* ==================================================================== */
/* Integer macros vendored from the integers library                    */
/* ==================================================================== */
/* UInt8/UInt16 are backed by OCaml int (tagged). */
#define Uint8_val(V)            ((uint8_t)(Int_val(V)))
#define Uint16_val(V)           ((uint16_t)(Int_val(V)))
#define Integers_val_uint8(t)   (Val_int((uint8_t)(t)))
#define Integers_val_uint16(t)  (Val_int((uint16_t)(t)))
#define Int8_val(V)             ((int8_t)(Int_val(V)))
#define Int16_val(V)            ((int16_t)(Int_val(V)))
/* UInt64 is backed by OCaml int64 (a custom block). */
#define Uint64_val(V)           ((uint64_t)(Int64_val(V)))
#define Val_uint64(x)           (caml_copy_int64((int64_t)(x)))
/* Compatibility shim for generated code: integers_copy_uint64 -> Val_uint64 */
#define integers_copy_uint64(x) Val_uint64((uint64_t)(x))

/* ==================================================================== */
/* GIR record helpers                                                   */
/* ==================================================================== */

/* Wrap an owned C pointer in a custom block. The custom-block finalizer
 * dispatches by GType: if [type] is a registered boxed type the wrapped
 * pointer is freed with g_boxed_free (so per-type destructors like
 * gtk_tree_path_free run); otherwise it falls back to g_free. Pass
 * type == 0 for plain (non-boxed) records.
 *
 * This should only be used when you are assuming ownership of the
 * pointer for OCaml.
 */
CAMLexport value ml_gir_record_val_ptr_with_type(GType type, const void *src);

/* Convenience wrapper for records without a registered GType. Equivalent
 * to ml_gir_record_val_ptr_with_type(0, src) — the finalizer uses g_free.
 */
CAMLexport value ml_gir_record_val_ptr(const void *src);

/* Wrap a pointer to a record that C owns for the life of the program. The
 * finalizer leaves it alone. */
CAMLexport value ml_gir_record_val_static(const void *src);

/* Make an OCaml value for a record that belongs to C and that C will free later.
 * A signal handler gets such a record, for example. The garbage collector never
 * frees it.
 *
 * Call ml_gir_record_expire before C frees the record. After that call, using
 * the OCaml value raises Failure instead of reading freed memory. */
value ml_gir_record_val_borrowed(GType type, void *ptr);
void ml_gir_record_expire(value v);

/* Copy a record's bytes into g_malloc'd memory. Only for records whose struct
 * holds no pointers. */
CAMLexport void *ml_gir_record_dup(const void *src, size_t size);

/* Extract a C pointer from a gir_record custom block.
 * Raises Failure if the value is not a gir_record custom block or has a NULL pointer.
 */
CAMLexport const void *ml_gir_record_ptr_val(value v, const char *type_name);

/* Extract the GType captured at allocation time from a gir_record custom
 * block. Raises Failure if [v] is not a gir_record block. Returns 0 for
 * plain records allocated without a registered GType. */
CAMLexport GType ml_gir_record_gtype_val(value v);

/* Some records point into the value they came from, and C leaves it to the
 * caller to keep that value alive. An owner does that. A stub makes one, passes
 * C the pointer inside it, and hands it to the records that C returned. It is
 * freed with the last of them. */
typedef struct ocgtk_owner ocgtk_owner;

/* Keeps [v], a GObject or a boxed record, from being freed. If [v] is a record
 * that keeps something else from being freed, that is kept too. If [v] is a
 * record that belongs to C (see ml_gir_record_val_borrowed), this keeps a copy,
 * because we can't stop C from freeing the original. */
CAMLexport ocgtk_owner *ml_owner_of_value(value v);

/* Keeps a private copy of [v], which is a boxed record or a string. For values
 * that must not change, or that the collector can move, while C uses them. */
CAMLexport ocgtk_owner *ml_owner_of_copy(value v);

/* The pointer to give to C, in place of the one in [v]. */
CAMLexport void *ml_owner_ptr(const ocgtk_owner *owner);

/* Gives [owner] to every record in [result], which is a new record or an
 * option, a list, an array or a tuple of them. Takes over the caller's
 * reference to [owner], allocates nothing, and returns [result]. */
CAMLexport value ml_hold_owner(value result, ocgtk_owner *owner);

/* Keeps [object] alive for as long as the OCaml value [record], by adding a
 * reference to it. [record] must be a new boxed record that doesn't have an owner
 * yet. Does nothing if [object] is NULL. Doesn't allocate on the OCaml heap.
 * Returns [record]. */
CAMLexport value ml_keep_object(value record, gpointer object);

/* For C functions that overwrite [record] with [source], such as
 * gtk_text_iter_assign. An iterator is only usable while its buffer exists, so its
 * OCaml value keeps the buffer from being freed. After the overwrite, [record] has
 * to do that for the buffer of [source] instead of its old one.
 *
 * If [source] doesn't keep an object itself, [kept_object] is called to find it.
 * That happens for the iterators that GTK passes to a signal handler.
 * [kept_object] may return NULL if there is no object. */
CAMLexport void ml_share_kept_object(value record, value source,
                                     gpointer (*kept_object)(gconstpointer));

/* ==================================================================== */
/* Value records: structs that are OCaml records                        */
/* ==================================================================== */

/* The greatest gulong an OCaml int can be compared with. */
#define ML_MAX_GULONG \
    (sizeof(gulong) < sizeof(gint64) ? (gint64)G_MAXULONG : G_MAXINT64)

/* The OCaml int [v], for a field that holds [min] to [max]. Raises
 * Invalid_argument, naming the field, when it is outside them. */
CAMLexport gint64 ml_int_in_range(value v, gint64 min, gint64 max,
                                  const char *field);

/* Raises Invalid_argument, naming the field, unless the OCaml array has
 * [length] elements. */
CAMLexport void ml_check_array_length(value array, mlsize_t length,
                                      const char *field);

/* Raises Failure, naming the field, when a pointer that C never sets to NULL
 * is NULL. */
CAMLexport void ml_check_non_null(const void *ptr, const char *field);

/* A new OCaml array of the strings in a NULL-terminated array. NULL gives an
 * empty one. */
CAMLexport value ml_array_of_strv(char **strv);

/* A copy of an OCaml array of strings, ending with NULL, for g_strfreev to
 * free. An empty one gives NULL. */
CAMLexport char **ml_strv_of_array(value array);

/* Raises Failure: a NULL pointer has no fields to convert. */
CAMLnoreturn_start
CAMLexport void ml_raise_null_record(const char *record)
CAMLnoreturn_end;

/* ==================================================================== */
/* GObject helpers with automatic reference counting                   */
/* ==================================================================== */

/* Queues [value] to be unset later, on the main loop's thread. Finalizers must use
 * this to release an object or a boxed record, because releasing the last
 * reference to an object can run signal handlers, and OCaml code must not run
 * during garbage collection. Takes ownership of the contents of [value], so the
 * caller must not unset it. */
CAMLexport void ml_release_later(GValue *value);

/* Like g_object_ref and g_object_ref_sink, but these also accept instances of
 * classes that don't inherit from GObject: GtkExpression, GskRenderNode and
 * GdkEvent. */
CAMLexport gpointer ml_object_ref(gpointer object);
CAMLexport gpointer ml_object_ref_sink(gpointer object);

/* Adds a reference to the object in [v] and returns the object. Use it to pass
 * [v] to a C function that takes ownership of its argument (transfer full). The
 * OCaml value keeps its own reference. */
CAMLexport gpointer ml_object_ref_of_val(value v);

/* Wrap an object in a custom block whose finalizer releases one reference
 * by calling ml_release_later.
 * IMPORTANT: This function does NOT modify refcount - caller must handle
 * refcounting based on transfer-ownership attribute:
 *   - transfer-ownership="none": call ml_object_ref_sink() before wrapping
 *   - transfer-ownership="floating": call ml_object_ref_sink() before wrapping
 *   - transfer-ownership="full": pass directly (we already own the reference)
 */
CAMLexport value ml_gobject_val_of_ext(const void *gobject);

/* Extract GObject pointer from custom block (const version - preferred) */
CAMLexport const void* ml_gobject_ext_of_val(value val);

/* Non-const version for use with functions requiring mutable pointers */
#define GObject_ext_of_val(val) ((GObject*)ml_gobject_ext_of_val(val))

/* Nullable GObject variant - returns Val_none for NULL */
CAMLexport value ml_gobject_val_of_ext_option(const void *gobject);

/* ==================================================================== */
/* OCaml Value Helpers */
/* ==================================================================== */

#define Val_unit Val_int(0)
/* Val_bool and Bool_val are already defined in caml/mlvalues.h */

#define Val_optstring(s) ((s) ? caml_alloc_some(caml_copy_string(s)) : Val_none)
#define Val_option_string(s) Val_optstring(s)
#define String_option_val(v) ((v) == Val_none ? NULL : String_val(Some_val(v)))

#define Val_some(v) caml_alloc_some(v)
#define Val_none Val_int(0)
#define Some_val(v) Field(v, 0)
#define Is_some(v) Is_block(v)

#define Option_val(val, unwrap, default) ((val) == Val_none ? (default) : unwrap(Some_val(val)))

#define Val_emptylist Val_int(0)

/* Helper macro for option types */
#define Val_option(ptr, wrapper) ((ptr) ? Val_some(wrapper(ptr)) : Val_none)

/* ==================================================================== */
/* GObject/GLib Type Conversions (common for all libraries) */
/* ==================================================================== */

/* GClosure - custom block with finalizer (defined in ml_gobject.c) */
#define GClosure_val(val) (*((GClosure**)Data_custom_val(val)))

/* Exception-escape observation flag (defined in ml_gobject.c, accessed by test helpers) */
extern int ml_closure_exception_flag;

/* GType */
#define GType_val(val) ((GType)Long_val(val))
#define Val_GType(t) (Val_long(t))

/* ==================================================================== */
/* Bounded integer types (private int representation)                   */
/* ==================================================================== */

/* ocgtk bounded integer types backed by OCaml int (capital-I naming).
 * UInt8/UInt16/UInt32 use Long_val (wider than Int_val) which is safe for
 * the ranges these types cover on 64-bit OCaml runtimes.
 * Int8/Int16/Int16 with signed semantics are provided in the vendored
 * integers section above (Int8_val, Int16_val). */
#define UInt8_val(v)           ((uint8_t)(Long_val(v)))
#define Val_uint8(x)           (Val_long((uint8_t)(x)))
#define UInt16_val(v)          ((uint16_t)(Long_val(v)))
#define Val_uint16(x)          (Val_long((uint16_t)(x)))
#define Val_int16(x)           (Val_long((int16_t)(x)))
#define UInt32_val(v)          ((uint32_t)(Long_val(v)))
#define Val_uint32(x)          (Val_long((uint32_t)(x)))
#define Int32_val_bounded(v)   ((int32_t)(Long_val(v)))   /* avoids clash with caml Int32_val */
#define Val_int32_bounded(x)   (Val_long((int32_t)(x)))
#define Gsize_val(v)           ((gsize)(Long_val(v)))
#define Val_gsize(x)           (Val_long((gsize)(x)))

/* ==================================================================== */
/* String Utilities */
/* ==================================================================== */

value copy_string_check(const char *str);
value copy_string_g_free(char *str);
value copy_string_v(const gchar * const *v);

/* Copy an OCaml string to a newly allocated mutable C string.
   The returned string must be freed with g_free(). */
#define String_copy(val) (g_strdup(String_val(val)))

/* ==================================================================== */
/* List Conversions */
/* ==================================================================== */

/* Order: the head of the C list is the head of the OCaml list, for GList and
 * GSList, in both directions, whatever the elements are.
 *
 * Both kinds of list are cheap to extend at the head only, and adding each
 * element there while walking from the head gives the list reversed. Each
 * converter avoids that in its own way:
 *
 *   GList  -> OCaml  walks from the tail (->prev), adding cells at the head.
 *   GSList -> OCaml  has no ->prev, so it walks from the head and links each
 *                    new cell after the last one.
 *   OCaml  -> either adds nodes at the head, then calls g_(s)list_reverse once.
 *                    g_(s)list_append would walk the whole list each time.
 *
 * So a loop that only prepends, or a reverse call, is right or wrong depending
 * on the direction of the walk. Don't change one without the other.
 *
 * A result that looks backwards can be the order C uses:
 * gtk_size_group_get_widgets gives the widget added last first. The converters
 * must not hide that, as the order is part of what each C function documents.
 *
 * ocgtk/tests/test_list_order.ml checks every converter against C code that
 * follows ->next. */

/* GList conversions - function-based (existing) */
CAMLprim value Val_GList(GList *list, value (*func)(gpointer));
CAMLprim value Val_GList_free(GList *list, value (*func)(gpointer));
CAMLprim GList *GList_val(value list, gpointer (*func)(value));

/* GSList conversions - function-based (existing) */
CAMLprim value Val_GSList(GSList *list, value (*func)(gpointer));
CAMLprim value Val_GSList_free(GSList *list, value (*func)(gpointer));
CAMLprim GSList *GSList_val(value list, gpointer (*func)(value));

/* ==================================================================== */
/* List Conversions - Macro-based (for generated code) */
/* ==================================================================== */

/**
 * GList: C -> OCaml, in the same order
 *
 * Walks from the tail, because each cell is added at the head of the result.
 *
 * REQUIRED: Function must declare CAMLlocal3(result, item, cell) before use
 *
 * Example:
 *   CAMLprim value example(value self) {
 *       CAMLparam1(self);
 *       CAMLlocal3(result, item, cell);  // MUST be at function scope
 *       GList* c_list = gtk_something_get_list(...);
 *       Val_GList_with(c_list, result, item, cell, Val_GtkWidget((GtkWidget*)_tmp->data));
 *       g_list_free(c_list);
 *       CAMLreturn(result);
 *   }
 */
#define Val_GList_with(list, result_var, item_var, cell_var, elem_conv_expr) \
    do { \
        result_var = Val_emptylist; \
        GList *_tmp = g_list_last(list); \
        while (_tmp != NULL) { \
            item_var = (elem_conv_expr); \
            cell_var = caml_alloc_small(2, 0); \
            Field(cell_var, 0) = item_var; \
            Field(cell_var, 1) = result_var; \
            result_var = cell_var; \
            _tmp = _tmp->prev; \
        } \
    } while(0)

/**
 * GSList: C -> OCaml, in the same order
 *
 * REQUIRED: Function must declare CAMLlocal3(result, item, cell) before use
 *
 * A GSList can't be walked from its tail, so this walks from the head and links
 * each new cell after cell_var, the last one so far. Adding cells at the head,
 * as Val_GList_with does, would reverse the list.
 */
#define Val_GSList_with(list, result_var, item_var, cell_var, elem_conv_expr) \
    do { \
        result_var = Val_emptylist; \
        GSList *_tmp = (list); \
        while (_tmp != NULL) { \
            item_var = (elem_conv_expr); \
            value _last = caml_alloc_small(2, 0); \
            Field(_last, 0) = item_var; \
            Field(_last, 1) = Val_emptylist; \
            if (result_var == Val_emptylist) result_var = _last; \
            else caml_modify(&Field(cell_var, 1), _last); \
            cell_var = _last; \
            _tmp = _tmp->next; \
        } \
    } while(0)

/**
 * OCaml list -> GList, in the same order: g_list_reverse undoes the reversal
 * that comes from prepending.
 * Returns GList* (caller must free if transfer-ownership="none")
 */
#define GList_val_with(ml_list, result_var, elem_conv_expr) \
    do { \
        result_var = NULL; \
        value _iter = (ml_list); \
        while (_iter != Val_emptylist) { \
            gpointer _elem = (gpointer)(elem_conv_expr); \
            result_var = g_list_prepend(result_var, _elem); \
            _iter = Field(_iter, 1); \
        } \
        result_var = g_list_reverse(result_var); \
    } while(0)

/**
 * OCaml list -> GSList, in the same order, as for GList_val_with
 */
#define GSList_val_with(ml_list, result_var, elem_conv_expr) \
    do { \
        result_var = NULL; \
        value _iter = (ml_list); \
        while (_iter != Val_emptylist) { \
            gpointer _elem = (gpointer)(elem_conv_expr); \
            result_var = g_slist_prepend(result_var, _elem); \
            _iter = Field(_iter, 1); \
        } \
        result_var = g_slist_reverse(result_var); \
    } while(0)

/* ==================================================================== */
/* Error Handling */
/* ==================================================================== */

CAMLprim void ml_raise_gerror(GError *err);

/* Result type construction for error handling */
/* OCaml result type: type ('a, 'b) result = Ok of 'a | Error of 'b */
/* Ok is tag 0, Error is tag 1 */

/* Result type construction for error handling */
/* These are defined in wrappers.c */
value Res_Ok(value v);
value Res_Error(value v);

/* Special case for unit result */
#define ValUnit Val_unit

/* GError custom block — defined in wrappers.c */
extern struct custom_operations ocgtk_gerror_ops;
value Val_GError(const GError *error);
/* Takes over the error instead of copying it. */
value GError_adopt_to_ml(GError *error);
#define GError_val(v) (*((GError**)Data_custom_val(v)))
/* A copy, for a C function that takes ownership of the error. */
#define GError_copy_from_ml(v) g_error_copy(GError_val(v))

/* ==================================================================== */
/* GValue */
/* ==================================================================== */

CAMLprim GValue *GValue_val(value val);

/* Wrap a borrowed const GValue* into an owned Gobject.Value.t OCaml value.
   Copies the GValue contents via g_value_copy so the caller (GTK) retains
   ownership of the original.  The returned block's finalizer calls
   g_value_unset.  src must not be NULL (caller must check). */
extern value Val_GValue_copy(const GValue *src);

/* The boxed pointer inside a Gobject.Value.t, which keeps it. Raises
   Invalid_argument if the GValue does not hold a [type]. May be NULL. */
CAMLexport const void *ml_gvalue_boxed_ptr(value val, GType type);

/* A new Gobject.Value.t holding a copy of [boxed]. */
CAMLexport value ml_gvalue_of_boxed_ptr(GType type, const void *boxed);

/* The struct that the emitter of a signal passed as argument [pos], for a
   handler to write to. Raises Failure when the handler has returned, since the
   struct may be gone, and Invalid_argument if the argument is not a [type]. */
CAMLexport void *ml_closure_boxed_arg(value argv, value pos, GType type);

/* ==================================================================== */
/* GVariant                                                             */
/* ==================================================================== */

/* Defined in ml_gvariant.c - wrap/unwrap GVariant with ref counting */
CAMLexport value Val_GVariant(GVariant *variant);
#define GVariant_val(val) (*((GVariant**)Data_custom_val(val)))

/* ==================================================================== */
/* GVariantType                                                         */
/* ==================================================================== */

/* Defined in ml_gvariant_type.c - wrap/unwrap GVariantType with copy/free */
CAMLexport value Val_GVariantType(const GVariantType *type);
#define GVariantType_val(val) (*((GVariantType**)Data_custom_val(val)))

/* ==================================================================== */
/* GBytes                                                                */
/* ==================================================================== */

/* Defined in ml_glib_bytes.c - wrap/unwrap GBytes with ref counting */
CAMLexport value Val_GBytes(GBytes *bytes);
#define GBytes_val(val) (*((GBytes**)Data_custom_val(val)))
/* A new reference, for a C function that takes ownership of the bytes. */
#define GBytes_ref_of_val(val) g_bytes_ref(GBytes_val(val))

typedef gchar utf8;

/* ==================================================================== */
/* Main loop                                                            */
/* ==================================================================== */

/* Run the default main context until [loop] quits, or for a single pass. The
 * OCaml runtime lock is released while waiting for events. Raise Failure if
 * another thread is running the main loop, and still is after a second. */
CAMLexport void ml_run_main_loop(GMainLoop *loop);
CAMLexport gboolean ml_run_main_loop_once(gboolean may_block);

/* Use this instead of g_main_loop_quit, which has no effect on a loop that
 * ml_run_main_loop can't start yet because of another thread. */
CAMLexport void ml_quit_main_loop(GMainLoop *loop);

/* Makes the default main context release the lock while it waits. Call it on the
 * thread that runs the loop. GDK replaces the poll function on macOS when it
 * opens the display, so this has to be called again after that. */
CAMLexport void ml_release_lock_while_polling(void);

/* A callback that GLib calls must run between these two if it uses the OCaml
 * runtime in any way. GDK on macOS can run callbacks while the loop waits, when
 * the lock is released. ml_enter_callback then takes it back, and
 * ml_leave_callback releases it again. Pass it the result of the first. */
CAMLexport gboolean ml_enter_callback(void);
CAMLexport void ml_leave_callback(gboolean entered);

/* Runs OCaml signal handlers and other work that the runtime has put off, such as
 * a garbage collection with other domains or another thread's turn. Logs an
 * exception from a handler. */
CAMLexport void ml_process_pending_actions(void);

/* Logs an exception that an OCaml callback raised as a GLib warning. It can't be
 * raised again, because it would jump over GLib's C code. */
CAMLexport void ml_log_exception(const char *source, value exn);

#endif /* _gtk4_wrappers_ */
