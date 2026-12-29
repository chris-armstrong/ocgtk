/* GENERATED CODE - DO NOT EDIT */
/* C bindings for KeymapKey */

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

value GdkKeymapKey_adopt_to_ml(const GdkKeymapKey *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GdkKeymapKey_copy_to_ml(const GdkKeymapKey *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(GdkKeymapKey)));
}

GdkKeymapKey *GdkKeymapKey_copy_from_ml(value val) {
  return ml_gir_record_dup(GdkKeymapKey_val(val), sizeof(GdkKeymapKey));
}


