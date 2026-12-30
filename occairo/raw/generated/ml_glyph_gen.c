/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Glyph */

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

#if CAIRO_VERSION >= CAIRO_VERSION_ENCODE(1,18,0)
value cairo_glyph_t_copy_to_ml(const cairo_glyph_t *ptr) {
  if (ptr == NULL) ml_raise_null_record("cairo.Glyph");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(3, 0);
  Store_field(result, 0, Val_long(ptr->index));
  Store_field(result, 1, caml_copy_double(ptr->x));
  Store_field(result, 2, caml_copy_double(ptr->y));
  CAMLreturn(result);
}

cairo_glyph_t *cairo_glyph_t_from_ml(value val, cairo_glyph_t *out) {
  *out = (cairo_glyph_t){0};
  out->index = ml_int_in_range(Field(val, 0), 0, ML_MAX_GULONG, "cairo.Glyph.index");
  out->x = Double_val(Field(val, 1));
  out->y = Double_val(Field(val, 2));
  return out;
}

value cairo_glyph_t_adopt_to_ml(const cairo_glyph_t *ptr) {
  value result = cairo_glyph_t_copy_to_ml(ptr);
  g_boxed_free(cairo_gobject_glyph_get_type(), (gpointer)ptr);
  return result;
}

cairo_glyph_t *cairo_glyph_t_copy_from_ml(value val) {
  return g_boxed_copy(cairo_gobject_glyph_get_type(), cairo_glyph_t_val(val));
}

#endif

#if CAIRO_VERSION >= CAIRO_VERSION_ENCODE(1,18,0)


GType cairo_gobject_glyph_get_type (void);


CAMLprim value ml_cairo_glyph_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(cairo_gobject_glyph_get_type()));
}

CAMLprim value ml_cairo_glyph_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(cairo_glyph_t_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, cairo_gobject_glyph_get_type())));
}

CAMLprim value ml_cairo_glyph_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(cairo_gobject_glyph_get_type(), cairo_glyph_t_val(val)));
}

CAMLprim value ml_cairo_glyph_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  cairo_glyph_t *target = ml_closure_boxed_arg(argv, pos, cairo_gobject_glyph_get_type());
  *target = *cairo_glyph_t_val(val);
  CAMLreturn(Val_unit);
}

#else


CAMLexport CAMLprim value ml_cairo_glyph_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("Glyph requires Cairo >= 1.18");
return Val_unit;
}

CAMLexport CAMLprim value ml_cairo_glyph_of_value(value gvalue)
{
CAMLparam1(gvalue);
(void)gvalue;
caml_failwith("Glyph requires Cairo >= 1.18");
return Val_unit;
}

CAMLexport CAMLprim value ml_cairo_glyph_to_value(value val)
{
CAMLparam1(val);
(void)val;
caml_failwith("Glyph requires Cairo >= 1.18");
return Val_unit;
}

CAMLexport CAMLprim value ml_cairo_glyph_set_closure_arg(value argv, value pos, value val)
{
CAMLparam3(argv, pos, val);
(void)argv;
(void)pos;
(void)val;
caml_failwith("Glyph requires Cairo >= 1.18");
return Val_unit;
}

#endif
