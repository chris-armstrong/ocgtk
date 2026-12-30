/* GENERATED CODE - DO NOT EDIT */
/* C bindings for RecentData */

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

value GtkRecentData_copy_to_ml(const GtkRecentData *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gtk.RecentData");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(7, 0);
  Store_field(result, 0, ptr->display_name ? caml_alloc_some(caml_copy_string(ptr->display_name)) : Val_none);
  Store_field(result, 1, ptr->description ? caml_alloc_some(caml_copy_string(ptr->description)) : Val_none);
  ml_check_non_null(ptr->mime_type, "Gtk.RecentData.mime_type");
  Store_field(result, 2, caml_copy_string(ptr->mime_type));
  ml_check_non_null(ptr->app_name, "Gtk.RecentData.app_name");
  Store_field(result, 3, caml_copy_string(ptr->app_name));
  ml_check_non_null(ptr->app_exec, "Gtk.RecentData.app_exec");
  Store_field(result, 4, caml_copy_string(ptr->app_exec));
  Store_field(result, 5, ml_array_of_strv(ptr->groups));
  Store_field(result, 6, Val_bool(ptr->is_private));
  CAMLreturn(result);
}

GtkRecentData *GtkRecentData_from_ml(value val, GtkRecentData *out) {
  *out = (GtkRecentData){
    .is_private = Bool_val(Field(val, 6)),
  };
  out->display_name = g_strdup(String_option_val(Field(val, 0)));
  out->description = g_strdup(String_option_val(Field(val, 1)));
  out->mime_type = g_strdup(String_val(Field(val, 2)));
  out->app_name = g_strdup(String_val(Field(val, 3)));
  out->app_exec = g_strdup(String_val(Field(val, 4)));
  out->groups = ml_strv_of_array(Field(val, 5));
  return out;
}

void GtkRecentData_clear(GtkRecentData *ptr) {
  g_free((gpointer)ptr->display_name);
  g_free((gpointer)ptr->description);
  g_free((gpointer)ptr->mime_type);
  g_free((gpointer)ptr->app_name);
  g_free((gpointer)ptr->app_exec);
  g_strfreev((gpointer)ptr->groups);
}


