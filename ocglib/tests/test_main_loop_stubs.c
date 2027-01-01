/* A poll function that behaves like the one that GDK installs on macOS: it runs
 * callbacks while the loop waits, and calls the poll function that it replaced
 * on a thread of its own. */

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

/* How many callbacks GLib believes are running on this thread. */
CAMLprim value ml_test_main_depth(value unit)
{
    (void)unit;
    return Val_int(g_main_depth());
}
