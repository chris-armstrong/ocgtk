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
value GtkAccessibleTextRange_copy_to_ml(const GtkAccessibleTextRange *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gtk.AccessibleTextRange");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, Val_gsize(ptr->start));
  Store_field(result, 1, Val_gsize(ptr->length));
  CAMLreturn(result);
}

GtkAccessibleTextRange *GtkAccessibleTextRange_from_ml(value val, GtkAccessibleTextRange *out) {
  *out = (GtkAccessibleTextRange){0};
  out->start = Gsize_val(Field(val, 0));
  out->length = Gsize_val(Field(val, 1));
  return out;
}

value GtkAccessibleTextRange_adopt_to_ml(const GtkAccessibleTextRange *ptr) {
  value result = GtkAccessibleTextRange_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GtkAccessibleTextRange *GtkAccessibleTextRange_copy_from_ml(value val) {
  return ml_gir_record_dup(GtkAccessibleTextRange_val(val), sizeof(GtkAccessibleTextRange));
}

#endif

#if GTK_CHECK_VERSION(4,14,0)


#else


#endif
