/* GENERATED CODE - DO NOT EDIT */
/* C bindings for PadActionEntry */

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

value GtkPadActionEntry_copy_to_ml(const GtkPadActionEntry *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gtk.PadActionEntry");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(5, 0);
  Store_field(result, 0, Val_GtkPadActionType(ptr->type));
  Store_field(result, 1, Val_int(ptr->index));
  Store_field(result, 2, Val_int(ptr->mode));
  ml_check_non_null(ptr->label, "Gtk.PadActionEntry.label");
  Store_field(result, 3, caml_copy_string(ptr->label));
  ml_check_non_null(ptr->action_name, "Gtk.PadActionEntry.action_name");
  Store_field(result, 4, caml_copy_string(ptr->action_name));
  CAMLreturn(result);
}

GtkPadActionEntry *GtkPadActionEntry_from_ml(value val, GtkPadActionEntry *out) {
  *out = (GtkPadActionEntry){0};
  out->type = GtkPadActionType_val(Field(val, 0));
  out->index = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "Gtk.PadActionEntry.index");
  out->mode = ml_int_in_range(Field(val, 2), G_MININT, G_MAXINT, "Gtk.PadActionEntry.mode");
  out->label = g_strdup(String_val(Field(val, 3)));
  out->action_name = g_strdup(String_val(Field(val, 4)));
  return out;
}

void GtkPadActionEntry_clear(GtkPadActionEntry *ptr) {
  g_free((gpointer)ptr->label);
  g_free((gpointer)ptr->action_name);
}


