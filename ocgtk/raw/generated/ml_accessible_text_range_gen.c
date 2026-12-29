/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AccessibleTextRange */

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

#if GTK_CHECK_VERSION(4,14,0)
value GtkAccessibleTextRange_adopt_to_ml(const GtkAccessibleTextRange *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GtkAccessibleTextRange_copy_to_ml(const GtkAccessibleTextRange *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(GtkAccessibleTextRange)));
}

GtkAccessibleTextRange *GtkAccessibleTextRange_copy_from_ml(value val) {
  return ml_gir_record_dup(GtkAccessibleTextRange_val(val), sizeof(GtkAccessibleTextRange));
}

#endif

#if GTK_CHECK_VERSION(4,14,0)


#else


#endif
