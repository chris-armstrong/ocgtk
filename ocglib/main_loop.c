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


/* Runs the GLib main loop so that other OCaml threads and domains can run while it
 * waits for events.
 *
 * The stubs that start a main loop call ml_run_main_loop or
 * ml_run_main_loop_once. GApplication starts its own loop in C, so the first
 * callback that ocglib runs there calls ml_release_lock_while_polling instead.
 * Code that GLib calls back puts ml_enter_callback and ml_leave_callback around
 * its use of OCaml. wrappers.h describes these functions.
 *
 * A thread needs the OCaml runtime lock to run OCaml code. While one thread holds
 * it, no other thread of the same domain can run, and other domains can't finish
 * a garbage collection if that thread is waiting in C code. GLib waits for events
 * in a "poll function", which a program can replace. The one in this file
 * releases the lock, waits, and takes the lock back.
 *
 * The lock is still held while GLib runs callbacks and while GTK draws. Blocking
 * GIO calls don't use this loop, so they hold the lock until they return. */

#include <errno.h>
#include <caml/mlvalues.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/signals.h>
#include <caml/threads.h>
#include <caml/version.h>
#include <glib.h>

#include "wrappers.h"

/* TRUE on a thread that has run the main loop from OCaml. GDK on macOS also
 * calls the poll function on a thread of its own, which OCaml doesn't know. */
static __thread gboolean runs_main_loop = FALSE;
/* TRUE while this thread waits for events without the lock. */
static __thread gboolean lock_released = FALSE;
/* TRUE while this thread is inside [wrapped_poll]. */
static __thread gboolean is_polling = FALSE;
/* TRUE if the last pass of the loop has run the pending actions. An action can
 * stay pending, such as a signal that this thread blocks. Without this, the loop
 * would never wait. */
static __thread gboolean actions_done = FALSE;
/* TRUE while [run_pending_actions] waits for its turn. Any thread can run it. */
static gint is_actions_source_queued = FALSE;

/* How long to wait for another thread to give up the main context. */
#define ACQUIRE_TIMEOUT G_TIME_SPAN_SECOND

/* The poll function that [poll_without_lock] replaced. */
static GPollFunc wrapped_poll = NULL;

CAMLexport gboolean ml_enter_callback(void) {
    if (!lock_released) return FALSE;
    caml_acquire_runtime_system();
    lock_released = FALSE;
    return TRUE;
}

static void release_lock(void) {
    lock_released = TRUE;
    /* caml_release_runtime_system would run OCaml signal handlers first. An
     * exception from one of them would jump over GLib's C code. */
    caml_enter_blocking_section_no_pending();
}

CAMLexport void ml_leave_callback(gboolean entered) {
    if (entered) release_lock();
}

CAMLexport void ml_process_pending_actions(void) {
    value result = caml_process_pending_actions_exn();
    if (Is_exception_result(result))
        ml_log_exception("signal handler", Extract_exception(result));
}

static gboolean run_pending_actions(gpointer data) {
    (void)data;
    gboolean entered = ml_enter_callback();
    g_atomic_int_set(&is_actions_source_queued, FALSE);
    actions_done = TRUE;
    ml_process_pending_actions();
    ml_leave_callback(entered);
    return G_SOURCE_REMOVE;
}

static gboolean holds_lock(void) {
#if OCAML_VERSION >= 50000
    return Caml_state_opt != NULL;
#else
    /* There is no way to ask before OCaml 5. */
    return TRUE;
#endif
}

static gint call_wrapped_poll(GPollFD *fds, guint count, gint timeout) {
    is_polling = TRUE;
    gint ready = wrapped_poll(fds, count, timeout);
    is_polling = FALSE;
    return ready;
}

static gint poll_without_lock(GPollFD *fds, guint count, gint timeout) {
    /* GDK's poll function on macOS calls the one that it replaced, which can be
     * this one. Calling [wrapped_poll] would then never end. */
    if (!runs_main_loop || is_polling) return g_poll(fds, count, timeout);
    if (!holds_lock()) return call_wrapped_poll(fds, count, timeout);

    /* Handlers can't run here, because they could run the loop again while GLib
     * is in the middle of a pass. This is also needed if the loop doesn't wait,
     * because it may never do so. Other threads then only get a turn, and other
     * domains only finish a garbage collection, in [run_pending_actions]. */
    gboolean has_actions = caml_check_pending_actions() && !actions_done;
    actions_done = FALSE;
    if (has_actions) {
        if (g_atomic_int_compare_and_exchange(&is_actions_source_queued, FALSE,
                                              TRUE))
            g_idle_add_full(G_MININT, run_pending_actions, NULL, NULL);
        return call_wrapped_poll(fds, count, 0);
    }
    if (timeout == 0) return call_wrapped_poll(fds, count, 0);

    /* Another thread can keep the lock for 50 ms once it has it, so only release
     * it if there is nothing to do. Other poll functions can also remove events
     * from a queue, and must not be called twice. */
    if (wrapped_poll == g_poll) {
        gint ready = g_poll(fds, count, 0);
        if (ready != 0) return ready;
    }

    release_lock();
    gint ready = call_wrapped_poll(fds, count, timeout);
    int error = errno; /* GLib reads it */
    ml_enter_callback();
    errno = error;
    return ready;
}

CAMLexport void ml_release_lock_while_polling(void) {
    runs_main_loop = TRUE;
    GPollFunc current = g_main_context_get_poll_func(NULL);
    if (current == poll_without_lock) return;
    wrapped_poll = current;
    g_main_context_set_poll_func(NULL, poll_without_lock);
}

/* A loop that [acquire_context] waits for. Another thread can already quit it. */
typedef struct waiting_loop {
    GMainLoop *loop;
    gint has_quit;
    struct waiting_loop *next;
} waiting_loop;

static waiting_loop *waiting_loops = NULL;
static GMutex waiting_loops_lock;

static void add_waiting_loop(waiting_loop *waiting) {
    g_mutex_lock(&waiting_loops_lock);
    waiting->next = waiting_loops;
    waiting_loops = waiting;
    g_mutex_unlock(&waiting_loops_lock);
}

/* Returns whether the loop has quit. */
static gboolean remove_waiting_loop(waiting_loop *waiting) {
    g_mutex_lock(&waiting_loops_lock);
    waiting_loop **link = &waiting_loops;
    while (*link != waiting) link = &(*link)->next;
    *link = waiting->next;
    gboolean has_quit = waiting->has_quit;
    g_mutex_unlock(&waiting_loops_lock);
    return has_quit;
}

CAMLexport void ml_quit_main_loop(GMainLoop *loop) {
    g_mutex_lock(&waiting_loops_lock);
    for (waiting_loop *w = waiting_loops; w != NULL; w = w->next)
        if (w->loop == loop) g_atomic_int_set(&w->has_quit, TRUE);
    g_mutex_unlock(&waiting_loops_lock);
    g_main_loop_quit(loop);
}

/* Another thread can own the context for only a moment, such as while it calls
 * g_main_context_pending or returns from a loop that has quit. Raises Failure if
 * it keeps the context. That thread can need the lock to go on, so the lock is
 * released during the wait.
 *
 * Returns FALSE if [loop] has quit, and then doesn't own the context. [loop] is
 * NULL for a single pass. */
static gboolean acquire_context(GMainLoop *loop) {
    if (g_main_context_acquire(NULL)) return TRUE;
    gint64 deadline = g_get_monotonic_time() + ACQUIRE_TIMEOUT;
    gboolean is_acquired = FALSE;
    waiting_loop waiting = {loop, FALSE, NULL};
    add_waiting_loop(&waiting);
    caml_enter_blocking_section_no_pending();
    while (!is_acquired && !g_atomic_int_get(&waiting.has_quit) &&
           g_get_monotonic_time() < deadline) {
        g_usleep(100);
        is_acquired = g_main_context_acquire(NULL);
    }
    caml_leave_blocking_section();
    gboolean has_quit = remove_waiting_loop(&waiting);
    if (is_acquired && has_quit) g_main_context_release(NULL);
    if (!is_acquired && !has_quit)
        caml_failwith("another thread is already running the main loop");
    return !has_quit;
}

/* Call this after [acquire_context]. Returns what end_loop needs. The loop can be
 * a nested one, in a callback that runs while the outer loop polls. */
static gboolean start_loop(void) {
    ml_release_lock_while_polling();
    gboolean was_polling = is_polling;
    is_polling = FALSE;
    return was_polling;
}

static void end_loop(gboolean was_polling) {
    is_polling = was_polling;
    g_main_context_release(NULL);
}

CAMLexport void ml_run_main_loop(GMainLoop *loop) {
    if (!acquire_context(loop)) return;
    gboolean was_polling = start_loop();
    g_main_loop_run(loop);
    end_loop(was_polling);
}

CAMLexport gboolean ml_run_main_loop_once(gboolean may_block) {
    /* Otherwise this pass could be spent on them. */
    caml_process_pending_actions();
    if (!may_block) return g_main_context_iteration(NULL, FALSE);
    acquire_context(NULL);
    gboolean was_polling = start_loop();
    gboolean dispatched = g_main_context_iteration(NULL, TRUE);
    end_loop(was_polling);
    return dispatched;
}
