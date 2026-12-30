/* GENERATED CODE - DO NOT EDIT */
/* C bindings for RGBA */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gdk/gdk.h>
/* Include library-specific type conversions and forward declarations */
#include "gdk_decls.h"

value GdkRGBA_copy_to_ml(const GdkRGBA *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gdk.RGBA");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(4 * Double_wosize, Double_array_tag);
  Store_double_flat_field(result, 0, ptr->red);
  Store_double_flat_field(result, 1, ptr->green);
  Store_double_flat_field(result, 2, ptr->blue);
  Store_double_flat_field(result, 3, ptr->alpha);
  CAMLreturn(result);
}

GdkRGBA *GdkRGBA_from_ml(value val, GdkRGBA *out) {
  *out = (GdkRGBA){0};
  out->red = Double_flat_field(val, 0);
  out->green = Double_flat_field(val, 1);
  out->blue = Double_flat_field(val, 2);
  out->alpha = Double_flat_field(val, 3);
  return out;
}

value GdkRGBA_adopt_to_ml(const GdkRGBA *ptr) {
  value result = GdkRGBA_copy_to_ml(ptr);
  g_boxed_free(gdk_rgba_get_type(), (gpointer)ptr);
  return result;
}

GdkRGBA *GdkRGBA_copy_from_ml(value val) {
  return g_boxed_copy(gdk_rgba_get_type(), GdkRGBA_val(val));
}



CAMLexport CAMLprim value ml_gdk_rgba_to_string(value self)
{
CAMLparam1(self);

char* result = gdk_rgba_to_string(GdkRGBA_val(self));
CAMLreturn(caml_copy_string(result));
}

CAMLexport CAMLprim value ml_gdk_rgba_parse(value arg1)
{
CAMLparam1(arg1);
GdkRGBA *instance = &(GdkRGBA){0};

gboolean result = gdk_rgba_parse(instance, String_val(arg1));

CAMLlocal1(ret);
    if (!result) CAMLreturn(Val_none);
    ret = GdkRGBA_copy_to_ml(instance);
    CAMLreturn(Val_some(ret));
}

CAMLexport CAMLprim value ml_gdk_rgba_is_opaque(value self)
{
CAMLparam1(self);

gboolean result = gdk_rgba_is_opaque(GdkRGBA_val(self));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_gdk_rgba_is_clear(value self)
{
CAMLparam1(self);

gboolean result = gdk_rgba_is_clear(GdkRGBA_val(self));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_gdk_rgba_hash(value self)
{
CAMLparam1(self);

guint result = gdk_rgba_hash(GdkRGBA_val(self));
CAMLreturn(Val_int(result));
}

CAMLexport CAMLprim value ml_gdk_rgba_equal(value self, value arg1)
{
CAMLparam2(self, arg1);

gboolean result = gdk_rgba_equal(GdkRGBA_val(self), GdkRGBA_val(arg1));
CAMLreturn(Val_bool(result));
}

GType gdk_rgba_get_type (void);


CAMLprim value ml_gdk_rgb_a_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gdk_rgba_get_type()));
}

CAMLprim value ml_gdk_rgb_a_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(GdkRGBA_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, gdk_rgba_get_type())));
}

CAMLprim value ml_gdk_rgb_a_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(gdk_rgba_get_type(), GdkRGBA_val(val)));
}

CAMLprim value ml_gdk_rgb_a_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  GdkRGBA *target = ml_closure_boxed_arg(argv, pos, gdk_rgba_get_type());
  *target = *GdkRGBA_val(val);
  CAMLreturn(Val_unit);
}
