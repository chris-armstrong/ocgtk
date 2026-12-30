/* GENERATED CODE - DO NOT EDIT */
/* C bindings for PageRange */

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

value GtkPageRange_copy_to_ml(const GtkPageRange *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gtk.PageRange");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, Val_int(ptr->start));
  Store_field(result, 1, Val_int(ptr->end));
  CAMLreturn(result);
}

GtkPageRange *GtkPageRange_from_ml(value val, GtkPageRange *out) {
  *out = (GtkPageRange){0};
  out->start = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Gtk.PageRange.start");
  out->end = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "Gtk.PageRange.end");
  return out;
}

value GtkPageRange_adopt_to_ml(const GtkPageRange *ptr) {
  value result = GtkPageRange_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GtkPageRange *GtkPageRange_copy_from_ml(value val) {
  return ml_gir_record_dup(GtkPageRange_val(val), sizeof(GtkPageRange));
}


