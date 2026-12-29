/* GENERATED CODE - DO NOT EDIT */
/* C bindings for TimeCoord */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gdk/gdk.h>
/* Include library-specific type conversions and forward declarations */
#include "gdk_decls.h"

value GdkTimeCoord_adopt_to_ml(const GdkTimeCoord *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GdkTimeCoord_copy_to_ml(const GdkTimeCoord *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(GdkTimeCoord)));
}

GdkTimeCoord *GdkTimeCoord_copy_from_ml(value val) {
  return ml_gir_record_dup(GdkTimeCoord_val(val), sizeof(GdkTimeCoord));
}


