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

value GskColorStop_adopt_to_ml(const GskColorStop *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GskColorStop_copy_to_ml(const GskColorStop *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(GskColorStop)));
}

GskColorStop *GskColorStop_copy_from_ml(value val) {
  return ml_gir_record_dup(GskColorStop_val(val), sizeof(GskColorStop));
}


