/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Rectangle */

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

value GdkRectangle_copy_to_ml(const GdkRectangle *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gdk.Rectangle");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(4, 0);
  Store_field(result, 0, Val_int(ptr->x));
  Store_field(result, 1, Val_int(ptr->y));
  Store_field(result, 2, Val_int(ptr->width));
  Store_field(result, 3, Val_int(ptr->height));
  CAMLreturn(result);
}

GdkRectangle *GdkRectangle_from_ml(value val, GdkRectangle *out) {
  *out = (GdkRectangle){0};
  out->x = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Gdk.Rectangle.x");
  out->y = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "Gdk.Rectangle.y");
  out->width = ml_int_in_range(Field(val, 2), G_MININT, G_MAXINT, "Gdk.Rectangle.width");
  out->height = ml_int_in_range(Field(val, 3), G_MININT, G_MAXINT, "Gdk.Rectangle.height");
  return out;
}

value GdkRectangle_adopt_to_ml(const GdkRectangle *ptr) {
  value result = GdkRectangle_copy_to_ml(ptr);
  g_boxed_free(gdk_rectangle_get_type(), (gpointer)ptr);
  return result;
}

GdkRectangle *GdkRectangle_copy_from_ml(value val) {
  return g_boxed_copy(gdk_rectangle_get_type(), GdkRectangle_val(val));
}



CAMLexport CAMLprim value ml_gdk_rectangle_union(value self, value arg1)
{
CAMLparam2(self, arg1);
GdkRectangle out2 = {0};

gdk_rectangle_union(GdkRectangle_val(self), GdkRectangle_val(arg1), &out2);
CAMLreturn(GdkRectangle_copy_to_ml(&out2));
}

CAMLexport CAMLprim value ml_gdk_rectangle_intersect(value self, value arg1)
{
CAMLparam2(self, arg1);
GdkRectangle out2 = {0};

gboolean result = gdk_rectangle_intersect(GdkRectangle_val(self), GdkRectangle_val(arg1), &out2);
CAMLlocal1(ret);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, Val_bool(result));
    Store_field(ret, 1, GdkRectangle_copy_to_ml(&out2));
    CAMLreturn(ret);
}

CAMLexport CAMLprim value ml_gdk_rectangle_equal(value self, value arg1)
{
CAMLparam2(self, arg1);

gboolean result = gdk_rectangle_equal(GdkRectangle_val(self), GdkRectangle_val(arg1));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_gdk_rectangle_contains_point(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

gboolean result = gdk_rectangle_contains_point(GdkRectangle_val(self), Int_val(arg1), Int_val(arg2));
CAMLreturn(Val_bool(result));
}

GType gdk_rectangle_get_type (void);


CAMLprim value ml_gdk_rectangle_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gdk_rectangle_get_type()));
}

CAMLprim value ml_gdk_rectangle_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(GdkRectangle_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, gdk_rectangle_get_type())));
}

CAMLprim value ml_gdk_rectangle_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(gdk_rectangle_get_type(), GdkRectangle_val(val)));
}

CAMLprim value ml_gdk_rectangle_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  GdkRectangle *target = ml_closure_boxed_arg(argv, pos, gdk_rectangle_get_type());
  *target = *GdkRectangle_val(val);
  CAMLreturn(Val_unit);
}
