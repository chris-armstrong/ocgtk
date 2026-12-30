/* GENERATED CODE - DO NOT EDIT */
/* C bindings for ParseLocation */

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

value GskParseLocation_copy_to_ml(const GskParseLocation *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gsk.ParseLocation");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(5, 0);
  Store_field(result, 0, Val_gsize(ptr->bytes));
  Store_field(result, 1, Val_gsize(ptr->chars));
  Store_field(result, 2, Val_gsize(ptr->lines));
  Store_field(result, 3, Val_gsize(ptr->line_bytes));
  Store_field(result, 4, Val_gsize(ptr->line_chars));
  CAMLreturn(result);
}

GskParseLocation *GskParseLocation_from_ml(value val, GskParseLocation *out) {
  *out = (GskParseLocation){0};
  out->bytes = Gsize_val(Field(val, 0));
  out->chars = Gsize_val(Field(val, 1));
  out->lines = Gsize_val(Field(val, 2));
  out->line_bytes = Gsize_val(Field(val, 3));
  out->line_chars = Gsize_val(Field(val, 4));
  return out;
}

value GskParseLocation_adopt_to_ml(const GskParseLocation *ptr) {
  value result = GskParseLocation_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GskParseLocation *GskParseLocation_copy_from_ml(value val) {
  return ml_gir_record_dup(GskParseLocation_val(val), sizeof(GskParseLocation));
}


