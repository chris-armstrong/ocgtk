/* C functions for the main loop tests, which imitate how GDK changes the GLib main
 * loop on macOS.
 *
 * ml_test_raise_sigint is separate from that. It sends a Unix signal.
 *
 * A test calls ml_test_poll_like_gdk_on_macos before it runs a loop, and
 * ml_test_restore_poll afterwards.
 *
 * GLib waits for events in a "poll function", and GDK replaces it on macOS. GDK's
 * function can run callbacks while it waits, and it calls the function that it
 * replaced on a thread of its own. The one in this file does both, so that the
 * tests can run on every system. It doesn't handle window events. */

#include <signal.h>
#include <glib.h>
#include <caml/mlvalues.h>

#define MAX_FDS 32

static GPollFunc replaced_poll = NULL;
static gboolean is_waiting = FALSE;

static gpointer poll_on_thread(gpointer data)
{
    (void)data;
    replaced_poll(NULL, 0, 1);
    return NULL;
}

static gint poll_like_gdk_on_macos(GPollFD *fds, guint count, gint timeout)
{
    if (timeout == 0 || is_waiting) return replaced_poll(fds, count, timeout);

    GMainContext *context = g_main_context_default();
    GPollFD own_fds[MAX_FDS];
    gint priority, own_timeout;

    is_waiting = TRUE;
    g_thread_join(g_thread_new("poll", poll_on_thread, NULL));
    g_main_context_prepare(context, &priority);
    gint own_count = g_main_context_query(context, priority, &own_timeout,
                                          own_fds, MAX_FDS);
    g_assert(own_count <= MAX_FDS);
    replaced_poll(own_fds, own_count, 0);
    if (g_main_context_check(context, priority, own_fds, own_count))
        g_main_context_dispatch(context);
    else
        g_usleep(1000);
    is_waiting = FALSE;
    return 0;
}

/* Replaces GLib's own poll function, or else the current one, which is ocglib's
 * after a loop has run. */
CAMLprim value ml_test_poll_like_gdk_on_macos(value replaces_ocglib)
{
    replaced_poll = Bool_val(replaces_ocglib)
        ? g_main_context_get_poll_func(NULL) : g_poll;
    g_main_context_set_poll_func(NULL, poll_like_gdk_on_macos);
    return Val_unit;
}

CAMLprim value ml_test_restore_poll(value unit)
{
    g_main_context_set_poll_func(NULL, g_poll);
    return unit;
}

/* Unlike Unix.kill, this leaves the OCaml handler waiting. */
CAMLprim value ml_test_raise_sigint(value unit)
{
    raise(SIGINT);
    return unit;
}

/* How many callbacks GLib believes are running on this thread. */
CAMLprim value ml_test_main_depth(value unit)
{
    (void)unit;
    return Val_int(g_main_depth());
}
