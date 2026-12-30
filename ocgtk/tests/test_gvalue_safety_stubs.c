/* test_gvalue_safety_stubs.c — OCaml C stubs for the GValue safety tests.
 *
 * ml_test_plain_record_new allocates a gir_record custom block with no
 * registered GType (box->type == 0, plain g_free finalizer). It is used to
 * check that ml_g_value_set_boxed rejects non-boxed records before GLib
 * ever sees the pointer. */

#include <string.h>
#include <glib.h>
#include <gtk/gtk.h>

#include <caml/mlvalues.h>
#include <caml/memory.h>

extern value ml_gir_record_val_ptr(const void *src);

CAMLprim value ml_test_plain_record_new(value unit)
{
    CAMLparam1(unit);
    gpointer payload = g_malloc0(64);
    CAMLreturn(ml_gir_record_val_ptr(payload));
}
