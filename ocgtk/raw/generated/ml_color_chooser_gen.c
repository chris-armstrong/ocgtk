/* GENERATED CODE - DO NOT EDIT */
/* C bindings for ColorChooser */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"
#include "converters.h"

#include <gtk/gtk.h>
/* Include library-specific type conversions and forward declarations */
#include "gtk_decls.h"


CAMLexport CAMLprim value ml_gtk_color_chooser_set_use_alpha(value self, value arg1)
{
CAMLparam2(self, arg1);

gtk_color_chooser_set_use_alpha(GtkColorChooser_val(self), Bool_val(arg1));
CAMLreturn(Val_unit);
}

CAMLexport CAMLprim value ml_gtk_color_chooser_set_rgba(value self, value arg1)
{
CAMLparam2(self, arg1);

gtk_color_chooser_set_rgba(GtkColorChooser_val(self), GdkRGBA_val(arg1));
CAMLreturn(Val_unit);
}

CAMLexport CAMLprim value ml_gtk_color_chooser_get_use_alpha(value self)
{
CAMLparam1(self);

gboolean result = gtk_color_chooser_get_use_alpha(GtkColorChooser_val(self));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_gtk_color_chooser_get_rgba(value self)
{
CAMLparam1(self);
GdkRGBA out1 = {0};

gtk_color_chooser_get_rgba(GtkColorChooser_val(self), &out1);
CAMLreturn(GdkRGBA_copy_to_ml(&out1));
}

CAMLexport CAMLprim value ml_gtk_color_chooser_add_palette(value self, value arg1, value arg2, value arg3)
{
CAMLparam4(self, arg1, arg2, arg3);
    int arg3_length = 0;
    GdkRGBA* c_arg3 = NULL;
    
    if (Is_some(arg3)) {
        value array = Some_val(arg3);
        arg3_length = Wosize_val(array);
        c_arg3 = (GdkRGBA*)g_malloc(sizeof(GdkRGBA) * arg3_length);
        for (int i = 0; i < arg3_length; i++) {
          c_arg3[i] = *GdkRGBA_val(Field(array, i));
        }
    }

gtk_color_chooser_add_palette(GtkColorChooser_val(self), GtkOrientation_val(arg1), Int_val(arg2), arg3_length, c_arg3);
    if (c_arg3) g_free(c_arg3);
CAMLreturn(Val_unit);
}
CAMLexport CAMLprim value ml_gtk_color_chooser_from_gobject(value obj)
{
    CAMLparam1(obj);
    GObject *gobj = GObject_ext_of_val(obj);
    if (!g_type_is_a(G_OBJECT_TYPE(gobj), GTK_TYPE_COLOR_CHOOSER)) {
        char msg[256];
        snprintf(msg, sizeof(msg),
            "from_gobject: object of type '%s' does not implement %s",
            G_OBJECT_TYPE_NAME(gobj), "GtkColorChooser");
        caml_failwith(msg);
    }
    g_object_ref(gobj);
    CAMLreturn(Val_GtkColorChooser((GtkColorChooser*)gobj));
}

GType gtk_color_chooser_get_type (void);


CAMLprim value ml_gtk_color_chooser_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gtk_color_chooser_get_type()));
}
