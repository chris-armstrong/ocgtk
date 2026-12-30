/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Rectangle */

#include <pango/pango.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <pango/pango.h>
/* Include library-specific type conversions and forward declarations */
#include "pango_decls.h"

value PangoRectangle_copy_to_ml(const PangoRectangle *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.Rectangle");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(4, 0);
  Store_field(result, 0, Val_int(ptr->x));
  Store_field(result, 1, Val_int(ptr->y));
  Store_field(result, 2, Val_int(ptr->width));
  Store_field(result, 3, Val_int(ptr->height));
  CAMLreturn(result);
}

PangoRectangle *PangoRectangle_from_ml(value val, PangoRectangle *out) {
  *out = (PangoRectangle){0};
  out->x = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Pango.Rectangle.x");
  out->y = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "Pango.Rectangle.y");
  out->width = ml_int_in_range(Field(val, 2), G_MININT, G_MAXINT, "Pango.Rectangle.width");
  out->height = ml_int_in_range(Field(val, 3), G_MININT, G_MAXINT, "Pango.Rectangle.height");
  return out;
}

value PangoRectangle_adopt_to_ml(const PangoRectangle *ptr) {
  value result = PangoRectangle_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoRectangle *PangoRectangle_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoRectangle_val(val), sizeof(PangoRectangle));
}


