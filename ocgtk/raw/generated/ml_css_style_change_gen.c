/* GENERATED CODE - DO NOT EDIT */
/* C bindings for CssStyleChange */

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

value GtkCssStyleChange_adopt_to_ml(const GtkCssStyleChange *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GtkCssStyleChange_static_to_ml(const GtkCssStyleChange *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_static(ptr);
}


