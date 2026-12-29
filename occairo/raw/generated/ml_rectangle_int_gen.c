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

value cairo_rectangle_int_t_adopt_to_ml(const cairo_rectangle_int_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(cairo_gobject_rectangle_int_get_type(), ptr);
}

value cairo_rectangle_int_t_copy_to_ml(const cairo_rectangle_int_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(cairo_gobject_rectangle_int_get_type(), g_boxed_copy(cairo_gobject_rectangle_int_get_type(), ptr));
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
