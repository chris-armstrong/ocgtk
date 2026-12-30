/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Shadow */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gsk/gsk.h>
/* Include library-specific type conversions and forward declarations */
#include "gsk_decls.h"

value GskShadow_copy_to_ml(const GskShadow *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gsk.Shadow");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(4, 0);
  Store_field(result, 0, GdkRGBA_copy_to_ml(&ptr->color));
  Store_field(result, 1, caml_copy_double(ptr->dx));
  Store_field(result, 2, caml_copy_double(ptr->dy));
  Store_field(result, 3, caml_copy_double(ptr->radius));
  CAMLreturn(result);
}

GskShadow *GskShadow_from_ml(value val, GskShadow *out) {
  *out = (GskShadow){0};
  out->color = *GdkRGBA_val(Field(val, 0));
  out->dx = Double_val(Field(val, 1));
  out->dy = Double_val(Field(val, 2));
  out->radius = Double_val(Field(val, 3));
  return out;
}

value GskShadow_adopt_to_ml(const GskShadow *ptr) {
  value result = GskShadow_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GskShadow *GskShadow_copy_from_ml(value val) {
  return ml_gir_record_dup(GskShadow_val(val), sizeof(GskShadow));
}


