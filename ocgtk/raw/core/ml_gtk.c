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

#include <gtk/gtk.h>
#include <gdk/gdk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>

#include "wrappers.h"

/* ========== Initialization and Main Loop ========== */

/* GTK4 Note: gtk_init_check() no longer takes argc/argv parameters.
 * Command-line argument parsing is now handled by GtkApplication.
 * We keep the argv parameter for API compatibility but just return it unchanged. */
CAMLprim value ml_gtk_init(value argv)
{
  CAMLparam1(argv);

  /* GTK4: gtk_init_check has signature: gboolean gtk_init_check(void) */
  if (!gtk_init_check()) {
    caml_failwith("GTK initialization failed");
  }

  /* Return argv unchanged (GTK4 doesn't process it) */
  CAMLreturn(argv);
}

/* GTK4 Note: gtk_main/gtk_main_quit were removed.
 * For testing, we use GLib's main loop directly.
 * Production apps should use GtkApplication. */

/* Two domains can call this at once. */
static GMainLoop *get_main_loop(void)
{
  static gsize main_loop = 0;
  if (g_once_init_enter(&main_loop))
    g_once_init_leave(&main_loop, (gsize)g_main_loop_new(NULL, FALSE));
  return (GMainLoop *)main_loop;
}

CAMLprim value ml_gtk_main(value unit)
{
  CAMLparam1(unit);
  ml_run_main_loop(get_main_loop());
  CAMLreturn(Val_unit);
}


/* ========== Main Loop ========== */

CAMLprim value ml_gtk_main_quit(value unit)
{
  CAMLparam1(unit);
  ml_quit_main_loop(get_main_loop());
  CAMLreturn(Val_unit);
}

CAMLprim value ml_gtk_main_iteration_do(value block)
{
  CAMLparam1(block);
  CAMLreturn(Val_bool(ml_run_main_loop_once(Bool_val(block))));
}

/* ========== Version ========== */

/* Runtime version — from the GTK shared library actually loaded */
CAMLprim value ml_gtk_get_major_version(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_int(gtk_get_major_version()));
}

CAMLprim value ml_gtk_get_minor_version(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_int(gtk_get_minor_version()));
}

CAMLprim value ml_gtk_get_micro_version(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_int(gtk_get_micro_version()));
}

/* Compile-time version — from the GTK headers used to build this library */
CAMLprim value ml_gtk_compile_major_version(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_int(GTK_MAJOR_VERSION));
}

CAMLprim value ml_gtk_compile_minor_version(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_int(GTK_MINOR_VERSION));
}

CAMLprim value ml_gtk_compile_micro_version(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_int(GTK_MICRO_VERSION));
}
