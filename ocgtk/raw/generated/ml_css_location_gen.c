/* GENERATED CODE - DO NOT EDIT */
/* C bindings for CssLocation */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"
#include "converters.h"

#include <gtk/gtk.h>
/* Include library-specific type conversions and forward declarations */
#include "gtk_decls.h"

value GtkCssLocation_adopt_to_ml(const GtkCssLocation *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GtkCssLocation_copy_to_ml(const GtkCssLocation *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(GtkCssLocation)));
}

GtkCssLocation *GtkCssLocation_copy_from_ml(value val) {
  return ml_gir_record_dup(GtkCssLocation_val(val), sizeof(GtkCssLocation));
}


