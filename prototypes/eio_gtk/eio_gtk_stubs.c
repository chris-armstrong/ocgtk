/* A GLib source that runs Eio's scheduler. It is ready when io_uring signals its
 * eventfd, or when the next Eio timer is due. */

#include <errno.h>
#include <sys/eventfd.h>
#include <unistd.h>
#include <caml/mlvalues.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/alloc.h>
#include <caml/memory.h>
#include <glib.h>
#include <glib-unix.h>

#include "wrappers.h"

typedef struct {
    GSource base;
    int fd;
    value run_ready; /* unit -> int */
    /* When to run next, on g_get_monotonic_time's clock. 0 is at once and -1 is
     * only for an event. g_source_set_ready_time would do, but each call wakes
     * the loop, which makes it poll twice. */
    gint64 due;
} eio_source;

static gboolean eio_prepare(GSource *base, gint *timeout) {
    gint64 due = ((eio_source *)base)->due;
    *timeout = -1;
    if (due < 0) return FALSE;
    gint64 wait = due == 0 ? 0 : due - g_source_get_time(base);
    if (wait <= 0) {
        *timeout = 0;
        return TRUE;
    }
    *timeout = (gint)MIN((wait + 999) / 1000, G_MAXINT);
    return FALSE;
}

/* GLib also checks the eventfd. */
static gboolean eio_check(GSource *base) {
    gint64 due = ((eio_source *)base)->due;
    return due >= 0 && due <= g_source_get_time(base);
}

static gboolean eio_dispatch(GSource *base, GSourceFunc f, gpointer data) {
    (void)f;
    (void)data;
    eio_source *source = (eio_source *)base;
    /* Clear the event first. One that arrives later wakes the loop again. */
    guint64 count;
    while (read(source->fd, &count, sizeof count) < 0 && errno == EINTR) {}
    /* A fiber can run a nested loop, which has to run the other fibers. */
    source->due = 0;
    gboolean entered = ml_enter_callback();
    value result = caml_callback_exn(source->run_ready, Val_unit);
    if (Is_exception_result(result)) {
        ml_log_exception("Eio scheduler", Extract_exception(result));
        result = Val_long(-1);
    }
    /* Nanoseconds until the next timer, 0 to run again at once, or -1 if there
     * is no timer. */
    gint64 ns = Long_val(result);
    source->due = ns <= 0 ? ns : g_get_monotonic_time() + (ns + 999) / 1000;
    ml_leave_callback(entered);
    return G_SOURCE_CONTINUE;
}

static void eio_finalize(GSource *base) {
    eio_source *source = (eio_source *)base;
    gboolean entered = ml_enter_callback();
    caml_remove_generational_global_root(&source->run_ready);
    ml_leave_callback(entered);
    close(source->fd);
}

static GSourceFuncs eio_source_funcs = {
    .prepare = eio_prepare,
    .check = eio_check,
    .dispatch = eio_dispatch,
    .finalize = eio_finalize,
};

/* The source stays valid until eio_gtk_source_destroy. */
#define Source_val(v) ((GSource *)Nativeint_val(v))

CAMLprim value eio_gtk_source_create(value priority, value run_ready) {
    CAMLparam2(priority, run_ready);
    int fd = eventfd(0, EFD_CLOEXEC | EFD_NONBLOCK);
    if (fd < 0) caml_failwith("eventfd");
    GSource *base = g_source_new(&eio_source_funcs, sizeof(eio_source));
    eio_source *source = (eio_source *)base;
    source->fd = fd;
    source->run_ready = run_ready;
    caml_register_generational_global_root(&source->run_ready);
    g_source_set_static_name(base, "Eio");
    g_source_set_priority(base, Int_val(priority));
    g_source_set_can_recurse(base, TRUE);
    g_source_add_unix_fd(base, fd, G_IO_IN);
    source->due = 0;
    g_source_attach(base, NULL);
    CAMLreturn(caml_copy_nativeint((intnat)base));
}

CAMLprim value eio_gtk_source_fd(value source) {
    return Val_int(((eio_source *)Source_val(source))->fd);
}

/* Only for the loop's own thread, because it doesn't wake the loop. */
CAMLprim value eio_gtk_source_kick(value source) {
    ((eio_source *)Source_val(source))->due = 0;
    return Val_unit;
}

CAMLprim value eio_gtk_source_destroy(value source) {
    CAMLparam1(source);
    GSource *base = Source_val(source);
    g_source_destroy(base);
    g_source_unref(base);
    CAMLreturn(Val_unit);
}
