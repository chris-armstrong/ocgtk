/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Rectangle */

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

value cairo_rectangle_t_copy_to_ml(const cairo_rectangle_t *ptr) {
  if (ptr == NULL) ml_raise_null_record("cairo.Rectangle");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(4 * Double_wosize, Double_array_tag);
  Store_double_flat_field(result, 0, ptr->x);
  Store_double_flat_field(result, 1, ptr->y);
  Store_double_flat_field(result, 2, ptr->width);
  Store_double_flat_field(result, 3, ptr->height);
  CAMLreturn(result);
}

cairo_rectangle_t *cairo_rectangle_t_from_ml(value val, cairo_rectangle_t *out) {
  *out = (cairo_rectangle_t){0};
  out->x = Double_flat_field(val, 0);
  out->y = Double_flat_field(val, 1);
  out->width = Double_flat_field(val, 2);
  out->height = Double_flat_field(val, 3);
  return out;
}

value cairo_rectangle_t_adopt_to_ml(const cairo_rectangle_t *ptr) {
  value result = cairo_rectangle_t_copy_to_ml(ptr);
  g_boxed_free(cairo_gobject_rectangle_get_type(), (gpointer)ptr);
  return result;
}

cairo_rectangle_t *cairo_rectangle_t_copy_from_ml(value val) {
  return g_boxed_copy(cairo_gobject_rectangle_get_type(), cairo_rectangle_t_val(val));
}



GType cairo_gobject_rectangle_get_type (void);


CAMLprim value ml_cairo_rectangle_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(cairo_gobject_rectangle_get_type()));
}

CAMLprim value ml_cairo_rectangle_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(cairo_rectangle_t_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, cairo_gobject_rectangle_get_type())));
}

CAMLprim value ml_cairo_rectangle_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(cairo_gobject_rectangle_get_type(), cairo_rectangle_t_val(val)));
}

CAMLprim value ml_cairo_rectangle_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  cairo_rectangle_t *target = ml_closure_boxed_arg(argv, pos, cairo_gobject_rectangle_get_type());
  *target = *cairo_rectangle_t_val(val);
  CAMLreturn(Val_unit);
}
