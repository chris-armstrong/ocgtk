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

value GskShadow_adopt_to_ml(const GskShadow *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GskShadow_copy_to_ml(const GskShadow *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(GskShadow)));
}

GskShadow *GskShadow_copy_from_ml(value val) {
  return ml_gir_record_dup(GskShadow_val(val), sizeof(GskShadow));
}


