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

value GtkCssLocation_copy_to_ml(const GtkCssLocation *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gtk.CssLocation");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(5, 0);
  Store_field(result, 0, Val_gsize(ptr->bytes));
  Store_field(result, 1, Val_gsize(ptr->chars));
  Store_field(result, 2, Val_gsize(ptr->lines));
  Store_field(result, 3, Val_gsize(ptr->line_bytes));
  Store_field(result, 4, Val_gsize(ptr->line_chars));
  CAMLreturn(result);
}

GtkCssLocation *GtkCssLocation_from_ml(value val, GtkCssLocation *out) {
  *out = (GtkCssLocation){0};
  out->bytes = Gsize_val(Field(val, 0));
  out->chars = Gsize_val(Field(val, 1));
  out->lines = Gsize_val(Field(val, 2));
  out->line_bytes = Gsize_val(Field(val, 3));
  out->line_chars = Gsize_val(Field(val, 4));
  return out;
}

value GtkCssLocation_adopt_to_ml(const GtkCssLocation *ptr) {
  value result = GtkCssLocation_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GtkCssLocation *GtkCssLocation_copy_from_ml(value val) {
  return ml_gir_record_dup(GtkCssLocation_val(val), sizeof(GtkCssLocation));
}


