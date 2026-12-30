/* GENERATED CODE - DO NOT EDIT */
/* C bindings for RectangleInt */

#include <cairo-gobject.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <cairo-gobject.h>
/* Include library-specific type conversions and forward declarations */
#include "cairo_decls.h"

value cairo_rectangle_int_t_copy_to_ml(const cairo_rectangle_int_t *ptr) {
  if (ptr == NULL) ml_raise_null_record("cairo.RectangleInt");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(4, 0);
  Store_field(result, 0, Val_int(ptr->x));
  Store_field(result, 1, Val_int(ptr->y));
  Store_field(result, 2, Val_int(ptr->width));
  Store_field(result, 3, Val_int(ptr->height));
  CAMLreturn(result);
}

cairo_rectangle_int_t *cairo_rectangle_int_t_from_ml(value val, cairo_rectangle_int_t *out) {
  *out = (cairo_rectangle_int_t){0};
  out->x = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "cairo.RectangleInt.x");
  out->y = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "cairo.RectangleInt.y");
  out->width = ml_int_in_range(Field(val, 2), G_MININT, G_MAXINT, "cairo.RectangleInt.width");
  out->height = ml_int_in_range(Field(val, 3), G_MININT, G_MAXINT, "cairo.RectangleInt.height");
  return out;
}

value cairo_rectangle_int_t_adopt_to_ml(const cairo_rectangle_int_t *ptr) {
  value result = cairo_rectangle_int_t_copy_to_ml(ptr);
  g_boxed_free(cairo_gobject_rectangle_int_get_type(), (gpointer)ptr);
  return result;
}

cairo_rectangle_int_t *cairo_rectangle_int_t_copy_from_ml(value val) {
  return g_boxed_copy(cairo_gobject_rectangle_int_get_type(), cairo_rectangle_int_t_val(val));
}



GType cairo_gobject_rectangle_int_get_type (void);


CAMLprim value ml_cairo_rectangle_int_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(cairo_gobject_rectangle_int_get_type()));
}

CAMLprim value ml_cairo_rectangle_int_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(cairo_rectangle_int_t_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, cairo_gobject_rectangle_int_get_type())));
}

CAMLprim value ml_cairo_rectangle_int_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(cairo_gobject_rectangle_int_get_type(), cairo_rectangle_int_t_val(val)));
}

CAMLprim value ml_cairo_rectangle_int_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  cairo_rectangle_int_t *target = ml_closure_boxed_arg(argv, pos, cairo_gobject_rectangle_int_get_type());
  *target = *cairo_rectangle_int_t_val(val);
  CAMLreturn(Val_unit);
}
