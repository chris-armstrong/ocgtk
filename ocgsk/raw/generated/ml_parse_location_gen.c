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

value GskParseLocation_adopt_to_ml(const GskParseLocation *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GskParseLocation_copy_to_ml(const GskParseLocation *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(GskParseLocation)));
}

GskParseLocation *GskParseLocation_copy_from_ml(value val) {
  return ml_gir_record_dup(GskParseLocation_val(val), sizeof(GskParseLocation));
}


