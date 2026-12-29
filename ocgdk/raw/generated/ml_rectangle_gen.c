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

value GdkRectangle_adopt_to_ml(const GdkRectangle *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gdk_rectangle_get_type(), ptr);
}

value GdkRectangle_copy_to_ml(const GdkRectangle *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gdk_rectangle_get_type(), g_boxed_copy(gdk_rectangle_get_type(), ptr));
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
