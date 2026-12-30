/* GENERATED CODE - DO NOT EDIT */
/* C bindings for RequestedSize */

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

value GtkRequestedSize_copy_to_ml(const GtkRequestedSize *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gtk.RequestedSize");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, Val_int(ptr->minimum_size));
  Store_field(result, 1, Val_int(ptr->natural_size));
  CAMLreturn(result);
}

GtkRequestedSize *GtkRequestedSize_from_ml(value val, GtkRequestedSize *out) {
  *out = (GtkRequestedSize){0};
  out->minimum_size = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Gtk.RequestedSize.minimum_size");
  out->natural_size = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "Gtk.RequestedSize.natural_size");
  return out;
}

value GtkRequestedSize_adopt_to_ml(const GtkRequestedSize *ptr) {
  value result = GtkRequestedSize_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GtkRequestedSize *GtkRequestedSize_copy_from_ml(value val) {
  return ml_gir_record_dup(GtkRequestedSize_val(val), sizeof(GtkRequestedSize));
}


