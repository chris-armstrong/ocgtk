/* GENERATED CODE - DO NOT EDIT */
/* C bindings for TextCluster */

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
value cairo_text_cluster_t_copy_to_ml(const cairo_text_cluster_t *ptr) {
  if (ptr == NULL) ml_raise_null_record("cairo.TextCluster");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, Val_int(ptr->num_bytes));
  Store_field(result, 1, Val_int(ptr->num_glyphs));
  CAMLreturn(result);
}

cairo_text_cluster_t *cairo_text_cluster_t_from_ml(value val, cairo_text_cluster_t *out) {
  *out = (cairo_text_cluster_t){0};
  out->num_bytes = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "cairo.TextCluster.num_bytes");
  out->num_glyphs = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "cairo.TextCluster.num_glyphs");
  return out;
}

value cairo_text_cluster_t_adopt_to_ml(const cairo_text_cluster_t *ptr) {
  value result = cairo_text_cluster_t_copy_to_ml(ptr);
  g_boxed_free(cairo_gobject_text_cluster_get_type(), (gpointer)ptr);
  return result;
}

cairo_text_cluster_t *cairo_text_cluster_t_copy_from_ml(value val) {
  return g_boxed_copy(cairo_gobject_text_cluster_get_type(), cairo_text_cluster_t_val(val));
}

#endif

#if CAIRO_VERSION >= CAIRO_VERSION_ENCODE(1,18,0)


GType cairo_gobject_text_cluster_get_type (void);


CAMLprim value ml_cairo_text_cluster_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(cairo_gobject_text_cluster_get_type()));
}

CAMLprim value ml_cairo_text_cluster_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(cairo_text_cluster_t_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, cairo_gobject_text_cluster_get_type())));
}

CAMLprim value ml_cairo_text_cluster_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(cairo_gobject_text_cluster_get_type(), cairo_text_cluster_t_val(val)));
}

CAMLprim value ml_cairo_text_cluster_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  cairo_text_cluster_t *target = ml_closure_boxed_arg(argv, pos, cairo_gobject_text_cluster_get_type());
  *target = *cairo_text_cluster_t_val(val);
  CAMLreturn(Val_unit);
}

#else


CAMLexport CAMLprim value ml_cairo_text_cluster_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("TextCluster requires Cairo >= 1.18");
return Val_unit;
}

CAMLexport CAMLprim value ml_cairo_text_cluster_of_value(value gvalue)
{
CAMLparam1(gvalue);
(void)gvalue;
caml_failwith("TextCluster requires Cairo >= 1.18");
return Val_unit;
}

CAMLexport CAMLprim value ml_cairo_text_cluster_to_value(value val)
{
CAMLparam1(val);
(void)val;
caml_failwith("TextCluster requires Cairo >= 1.18");
return Val_unit;
}

CAMLexport CAMLprim value ml_cairo_text_cluster_set_closure_arg(value argv, value pos, value val)
{
CAMLparam3(argv, pos, val);
(void)argv;
(void)pos;
(void)val;
caml_failwith("TextCluster requires Cairo >= 1.18");
return Val_unit;
}

#endif
