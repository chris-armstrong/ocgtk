/* GENERATED CODE - DO NOT EDIT */
/* C bindings for ColorStop */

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

value GskColorStop_copy_to_ml(const GskColorStop *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gsk.ColorStop");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, caml_copy_double(ptr->offset));
  Store_field(result, 1, GdkRGBA_copy_to_ml(&ptr->color));
  CAMLreturn(result);
}

GskColorStop *GskColorStop_from_ml(value val, GskColorStop *out) {
  *out = (GskColorStop){0};
  out->offset = Double_val(Field(val, 0));
  out->color = *GdkRGBA_val(Field(val, 1));
  return out;
}

value GskColorStop_adopt_to_ml(const GskColorStop *ptr) {
  value result = GskColorStop_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GskColorStop *GskColorStop_copy_from_ml(value val) {
  return ml_gir_record_dup(GskColorStop_val(val), sizeof(GskColorStop));
}


