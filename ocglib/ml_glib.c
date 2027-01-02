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

/* Minimal GLib C bindings for ocgtk
 *
 * This file provides basic GLib functionality needed for GTK4:
 * - Application name get/set
 * - Program name get/set
 * - List conversions (GList/GSList <-> OCaml list)
 * - Error handling (GError)
 */

#include <string.h>
#include <locale.h>
#include <glib.h>
#include <glib-object.h>

#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>
#include <caml/callback.h>
#include <caml/custom.h>
#include <caml/fail.h>
#include <caml/threads.h>

#include "wrappers.h"

/* ==================================================================== */
/* GLib Initialization */
/* ==================================================================== */

CAMLprim value ml_glib_init(value unit)
{
    CAMLparam1(unit);
    /* Initialize GLib error domain mappings */
    /* More error domains will be registered as needed */
    CAMLreturn(Val_unit);
}

/* ==================================================================== */
/* Application/Program Name Functions */
/* ==================================================================== */

CAMLprim value ml_g_get_prgname(value unit)
{
    CAMLparam1(unit);
    CAMLlocal1(res);

    const char *name = g_get_prgname();
    if (name == NULL)
        CAMLreturn(Val_int(0)); /* None */
    else {
        res = caml_alloc(1, 0); /* Some */
        Store_field(res, 0, caml_copy_string(name));
        CAMLreturn(res);
    }
}

CAMLprim value ml_g_set_prgname(value name)
{
    CAMLparam1(name);
    g_set_prgname(String_val(name));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_get_application_name(value unit)
{
    CAMLparam1(unit);
    CAMLlocal1(res);

    const char *name = g_get_application_name();
    if (name == NULL)
        CAMLreturn(Val_int(0)); /* None */
    else {
        res = caml_alloc(1, 0); /* Some */
        Store_field(res, 0, caml_copy_string(name));
        CAMLreturn(res);
    }
}

CAMLprim value ml_g_set_application_name(value name)
{
    CAMLparam1(name);
    g_set_application_name(String_val(name));
    CAMLreturn(Val_unit);
}

/* ==================================================================== */
/* List Conversion Utilities */
/* ==================================================================== */

/* These keep the order of the list. "Order" in wrappers.h explains how. */

/* Convert GList to OCaml list */
CAMLprim value Val_GList(GList *list, value (*func)(gpointer))
{
    CAMLparam0();
    CAMLlocal3(res, cons, tmp);

    res = Val_emptylist;
    GList *tmp_list = g_list_last(list);

    while (tmp_list != NULL) {
        tmp = func(tmp_list->data);
        cons = caml_alloc_small(2, 0);
        Field(cons, 0) = tmp;
        Field(cons, 1) = res;
        res = cons;
        tmp_list = tmp_list->prev;
    }

    CAMLreturn(res);
}

/* Convert GList to OCaml list and free the GList */
CAMLprim value Val_GList_free(GList *list, value (*func)(gpointer))
{
    CAMLparam0();
    CAMLlocal1(res);

    res = Val_GList(list, func);
    g_list_free(list);
    CAMLreturn(res);
}

/* Convert OCaml list to GList */
CAMLprim GList *GList_val(value list, gpointer (*func)(value))
{
    GList *res = NULL;

    while (list != Val_emptylist) {
        /* Validate list cell structure */
        if (!Is_block(list) || Wosize_val(list) < 2) {
            g_list_free(res);
            caml_invalid_argument("GList_val: malformed list");
        }
        res = g_list_prepend(res, func(Field(list, 0)));
        list = Field(list, 1);
    }

    return g_list_reverse(res);
}

/* Convert GSList to OCaml list
 * Note: GSList is a singly-linked list (no ->prev pointer)
 */
CAMLprim value Val_GSList(GSList *list, value (*func)(gpointer))
{
    CAMLparam0();
    CAMLlocal3(res, cons, tmp);

    res = Val_emptylist;

    /* A GSList has no ->prev, so make a reversed copy to walk. */
    GList *glist = NULL;
    GSList *tmp_list = list;
    while (tmp_list != NULL) {
        glist = g_list_prepend(glist, tmp_list->data);
        tmp_list = tmp_list->next;
    }

    /* Adding cells at the head reverses it again, into the original order. */
    GList *g = glist;
    while (g != NULL) {
        tmp = func(g->data);
        cons = caml_alloc_small(2, 0);
        Field(cons, 0) = tmp;
        Field(cons, 1) = res;
        res = cons;
        g = g->next;
    }

    g_list_free(glist);
    CAMLreturn(res);
}

/* Convert GSList to OCaml list and free the GSList */
CAMLprim value Val_GSList_free(GSList *list, value (*func)(gpointer))
{
    CAMLparam0();
    CAMLlocal1(res);

    res = Val_GSList(list, func);
    g_slist_free(list);
    CAMLreturn(res);
}

/* Convert OCaml list to GSList */
CAMLprim GSList *GSList_val(value list, gpointer (*func)(value))
{
    GSList *res = NULL;

    while (list != Val_emptylist) {
        /* Validate list cell structure */
        if (!Is_block(list) || Wosize_val(list) < 2) {
            g_slist_free(res);
            caml_invalid_argument("GSList_val: malformed list");
        }
        res = g_slist_prepend(res, func(Field(list, 0)));
        list = Field(list, 1);
    }

    return g_slist_reverse(res);
}

/* ==================================================================== */
/* Error Handling (GError) */
/* ==================================================================== */

/* Raise OCaml exception from GError */
CAMLprim void ml_raise_gerror(GError *err)
{
    static const value *exn = NULL;
    CAMLparam0();
    CAMLlocal1(arg);

    if (exn == NULL)
        exn = caml_named_value("gerror");

    if (err) {
        arg = caml_alloc_small(2, 0);
        Field(arg, 0) = Val_int(err->code);
        Field(arg, 1) = caml_copy_string(err->message);
        g_error_free(err);
    } else {
        arg = caml_alloc_small(2, 0);
        Field(arg, 0) = Val_int(0);
        Field(arg, 1) = caml_copy_string("Unknown GLib error");
    }

    caml_raise_with_arg(*exn, arg);
    CAMLreturn0;
}

/* ==================================================================== */
/* String Utilities */
/* ==================================================================== */

/* Copy a NULL-terminated array of strings to OCaml string list */
value copy_string_v(const gchar * const *v)
{
    CAMLparam0();
    CAMLlocal4(h, p, c, s);

    h = p = Val_emptylist;
    while (*v != NULL) {
        s = caml_copy_string(*v);
        c = caml_alloc_small(2, 0);
        Field(c, 0) = s;
        Field(c, 1) = Val_emptylist;
        if (p == Val_emptylist)
            h = c;
        else
            Store_field(p, 1, c);
        p = c;
        v++;
    }

    CAMLreturn(h);
}

/* Copy a string and free it with g_free */
CAMLprim value copy_string_g_free(char *str)
{
    CAMLparam0();
    CAMLlocal1(res);

    res = caml_copy_string(str != NULL ? str : "");
    g_free(str);
    CAMLreturn(res);
}

/* Check if string is NULL and copy appropriately */
value copy_string_check(const char *str)
{
    if (str == NULL)
        return caml_copy_string("");
    else
        return caml_copy_string(str);
}

/* ==================================================================== */
/* Main Event Loop */
/* ==================================================================== */

/* The garbage collector frees the loop, not [Main.destroy], because another
 * thread can still call [Main.quit] after that. */
typedef struct {
    GMainLoop *loop;
    gint is_destroyed;
} main_loop;

#define Main_loop_val(val) ((main_loop *)Data_custom_val(val))
#define GMainLoop_val(val) (Main_loop_val(val)->loop)

static void finalize_main_loop(value val)
{
    g_main_loop_unref(GMainLoop_val(val));
}

static struct custom_operations main_loop_ops = {
    "ocgtk.gmainloop",
    finalize_main_loop,
    custom_compare_default,
    custom_hash_default,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default
};

/* Create a new main loop */
CAMLprim value ml_g_main_new(value is_running)
{
    CAMLparam1(is_running);
    value result = caml_alloc_custom(&main_loop_ops, sizeof(main_loop), 0, 1);
    GMainLoop_val(result) = g_main_loop_new(NULL, Bool_val(is_running));
    Main_loop_val(result)->is_destroyed = FALSE;
    CAMLreturn(result);
}

/* Run a main loop */
CAMLprim value ml_g_main_run(value loop)
{
    CAMLparam1(loop);
    if (g_atomic_int_get(&Main_loop_val(loop)->is_destroyed))
        caml_invalid_argument("Glib.Main.run: the loop has been destroyed");
    ml_run_main_loop(GMainLoop_val(loop));
    CAMLreturn(Val_unit);
}

/* Check if main loop is running */
CAMLprim value ml_g_main_is_running(value loop)
{
    CAMLparam1(loop);
    CAMLreturn(Val_bool(g_main_loop_is_running(GMainLoop_val(loop))));
}

/* Quit a main loop */
CAMLprim value ml_g_main_quit(value loop)
{
    CAMLparam1(loop);
    ml_quit_main_loop(GMainLoop_val(loop));
    CAMLreturn(Val_unit);
}

CAMLprim value ml_g_main_destroy(value loop)
{
    CAMLparam1(loop);
    g_atomic_int_set(&Main_loop_val(loop)->is_destroyed, TRUE);
    CAMLreturn(Val_unit);
}

/* Run one iteration of the main context (updated for GTK4/GLib 2.66+) */
CAMLprim value ml_g_main_iteration(value may_block)
{
    CAMLparam1(may_block);
    CAMLreturn(Val_bool(ml_run_main_loop_once(Bool_val(may_block))));
}

/* Check if events are pending (updated for GTK4/GLib 2.66+) */
CAMLprim value ml_g_main_pending(value unit)
{
    CAMLparam1(unit);
    CAMLreturn(Val_bool(g_main_context_pending(NULL)));
}

/* ==================================================================== */
/* Timeout and Idle Callbacks */
/* ==================================================================== */

/* Callback data structure for timeout/idle */
typedef struct {
    value closure;
} ml_callback_data;

/* Generic callback function for timeout/idle */
static gboolean ml_callback_func(gpointer data)
{
    ml_callback_data *cbd = (ml_callback_data *)data;
    gboolean entered = ml_enter_callback();
    gboolean keep = G_SOURCE_REMOVE;

    /* Otherwise they would run in the callback, and an exception from a signal
     * handler would look like one from the callback. */
    ml_process_pending_actions();
    if (g_source_is_destroyed(g_main_current_source())) {
        ml_leave_callback(entered);
        return G_SOURCE_REMOVE;
    }

    value result = caml_callback_exn(cbd->closure, Val_unit);
    if (Is_exception_result(result))
        ml_log_exception("timeout or idle callback", Extract_exception(result));
    else
        keep = Bool_val(result);

    ml_leave_callback(entered);
    return keep;
}

/* Destroy notify for callback data */
static void ml_callback_destroy(gpointer data)
{
    ml_callback_data *cbd = (ml_callback_data *)data;
    gboolean entered = ml_enter_callback();
    caml_remove_global_root(&cbd->closure);
    ml_leave_callback(entered);
    g_free(cbd);
}

/* Add a timeout callback */
CAMLprim value ml_g_timeout_add(value o_prio, value interval, value clos)
{
    CAMLparam3(o_prio, interval, clos);
    intnat ms = Long_val(interval);
    if (ms < 0 || (guint64)ms > G_MAXUINT)
        caml_invalid_argument(
            "Glib.Timeout.add: ms must be between 0 and 4294967295");
    ml_callback_data *cbd = g_new(ml_callback_data, 1);
    guint id;

    /* Check allocation success */
    if (cbd == NULL) {
        caml_raise_out_of_memory();
    }

    cbd->closure = clos;
    caml_register_global_root(&cbd->closure);

    if (o_prio == Val_none) {
        id = g_timeout_add_full(G_PRIORITY_DEFAULT,
                                 (guint)ms,
                                 ml_callback_func,
                                 cbd,
                                 ml_callback_destroy);
    } else {
        id = g_timeout_add_full(Int_val(Some_val(o_prio)),
                                 (guint)ms,
                                 ml_callback_func,
                                 cbd,
                                 ml_callback_destroy);
    }

    CAMLreturn(Val_int(id));
}

/* Remove a timeout */
CAMLprim value ml_g_timeout_remove(value id)
{
    CAMLparam1(id);
    CAMLreturn(Val_bool(g_source_remove(Int_val(id))));
}

/* Add an idle callback */
CAMLprim value ml_g_idle_add(value o_prio, value clos)
{
    CAMLparam2(o_prio, clos);
    ml_callback_data *cbd = g_new(ml_callback_data, 1);
    guint id;

    /* Check allocation success */
    if (cbd == NULL) {
        caml_raise_out_of_memory();
    }

    cbd->closure = clos;
    caml_register_global_root(&cbd->closure);

    if (o_prio == Val_none) {
        id = g_idle_add_full(G_PRIORITY_DEFAULT_IDLE,
                              ml_callback_func,
                              cbd,
                              ml_callback_destroy);
    } else {
        id = g_idle_add_full(Int_val(Some_val(o_prio)),
                              ml_callback_func,
                              cbd,
                              ml_callback_destroy);
    }

    CAMLreturn(Val_int(id));
}

/* Remove an idle callback */
CAMLprim value ml_g_idle_remove(value id)
{
    CAMLparam1(id);
    CAMLreturn(Val_bool(g_source_remove(Int_val(id))));
}

/* ==================================================================== */
/* UTF-8 and String Conversion */
/* ==================================================================== */

/* Validate UTF-8 string */
CAMLprim value ml_g_utf8_validate(value str)
{
    CAMLparam1(str);
    const char *s = String_val(str);
    gsize len = caml_string_length(str);
    CAMLreturn(Val_bool(g_utf8_validate(s, len, NULL)));
}

/* Convert string between character sets */
CAMLprim value ml_g_convert(value str, value to_codeset, value from_codeset)
{
    CAMLparam3(str, to_codeset, from_codeset);
    CAMLlocal1(result);
    GError *err = NULL;
    gchar *converted;
    gsize bytes_read, bytes_written;

    converted = g_convert(String_val(str),
                          caml_string_length(str),
                          String_val(to_codeset),
                          String_val(from_codeset),
                          &bytes_read,
                          &bytes_written,
                          &err);

    if (err != NULL) {
        ml_raise_gerror(err);
    }

    result = caml_copy_string(converted != NULL ? converted : "");
    g_free(converted);

    CAMLreturn(result);
}

/* Convert locale to UTF-8 */
CAMLprim value ml_g_locale_to_utf8(value str)
{
    CAMLparam1(str);
    CAMLlocal1(result);
    GError *err = NULL;
    gchar *converted;
    gsize bytes_read, bytes_written;

    converted = g_locale_to_utf8(String_val(str),
                                   caml_string_length(str),
                                   &bytes_read,
                                   &bytes_written,
                                   &err);

    if (err != NULL) {
        ml_raise_gerror(err);
    }

    result = caml_copy_string(converted != NULL ? converted : "");
    g_free(converted);

    CAMLreturn(result);
}

/* Convert UTF-8 to locale */
CAMLprim value ml_g_locale_from_utf8(value str)
{
    CAMLparam1(str);
    CAMLlocal1(result);
    GError *err = NULL;
    gchar *converted;
    gsize bytes_read, bytes_written;

    converted = g_locale_from_utf8(String_val(str),
                                     caml_string_length(str),
                                     &bytes_read,
                                     &bytes_written,
                                     &err);

    if (err != NULL) {
        ml_raise_gerror(err);
    }

    result = caml_copy_string(converted != NULL ? converted : "");
    g_free(converted);

    CAMLreturn(result);
}

/* Convert filename to UTF-8 */
CAMLprim value ml_g_filename_to_utf8(value str)
{
    CAMLparam1(str);
    CAMLlocal1(result);
    GError *err = NULL;
    gchar *converted;
    gsize bytes_read, bytes_written;

    converted = g_filename_to_utf8(String_val(str),
                                     caml_string_length(str),
                                     &bytes_read,
                                     &bytes_written,
                                     &err);

    if (err != NULL) {
        ml_raise_gerror(err);
    }

    result = caml_copy_string(converted != NULL ? converted : "");
    g_free(converted);

    CAMLreturn(result);
}

/* Convert UTF-8 to filename */
CAMLprim value ml_g_filename_from_utf8(value str)
{
    CAMLparam1(str);
    CAMLlocal1(result);
    GError *err = NULL;
    gchar *converted;
    gsize bytes_read, bytes_written;

    converted = g_filename_from_utf8(String_val(str),
                                       caml_string_length(str),
                                       &bytes_read,
                                       &bytes_written,
                                       &err);

    if (err != NULL) {
        ml_raise_gerror(err);
    }

    result = caml_copy_string(converted != NULL ? converted : "");
    g_free(converted);

    CAMLreturn(result);
}

/* Get current charset */
CAMLprim value ml_g_get_charset(value unit)
{
    CAMLparam1(unit);
    CAMLlocal1(result);
    const char *charset;
    gboolean is_utf8;

    is_utf8 = g_get_charset(&charset);

    result = caml_alloc_tuple(2);
    Store_field(result, 0, Val_bool(is_utf8));
    Store_field(result, 1, caml_copy_string(charset));

    CAMLreturn(result);
}

/* Priority conversion helper
 * Note: Polymorphic variants are ordered alphabetically:
 * `DEFAULT, `DEFAULT_IDLE, `HIGH, `HIGH_IDLE, `LOW
 */
CAMLprim value ml_g_int_of_priority(value prio)
{
    CAMLparam1(prio);
    int result;
    switch (Int_val(prio)) {
        case 0: result = G_PRIORITY_DEFAULT; break;        /* `DEFAULT (alphabetically first) */
        case 1: result = G_PRIORITY_DEFAULT_IDLE; break;   /* `DEFAULT_IDLE */
        case 2: result = G_PRIORITY_HIGH; break;           /* `HIGH */
        case 3: result = G_PRIORITY_HIGH_IDLE; break;      /* `HIGH_IDLE */
        case 4: result = G_PRIORITY_LOW; break;            /* `LOW */
        default: result = G_PRIORITY_DEFAULT; break;
    }
    CAMLreturn(Val_int(result));
}
