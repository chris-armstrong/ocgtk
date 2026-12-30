/* test_value_records_stubs.c: emits a signal that passes a record, which
 * otherwise takes a click on a colour swatch. */

#include <gtk/gtk.h>

#include <caml/mlvalues.h>
#include <caml/memory.h>

extern void *ml_gobject_ext_of_val(value val);
extern const void *ml_gvalue_boxed_ptr(value val, GType type);

CAMLprim value ml_test_emit_color_activated(value chooser, value colour)
{
    CAMLparam2(chooser, colour);
    g_signal_emit_by_name(ml_gobject_ext_of_val(chooser), "color-activated",
        ml_gvalue_boxed_ptr(colour, GDK_TYPE_RGBA));
    CAMLreturn(Val_unit);
}
