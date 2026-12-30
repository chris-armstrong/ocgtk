/* GENERATED CODE - DO NOT EDIT */
/* C bindings for DBusErrorEntry */

#include <gio/gio.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gio/gio.h>
/* Include library-specific type conversions and forward declarations */
#include "gio_decls.h"

#if GLIB_CHECK_VERSION(2,26,0)
value GDBusErrorEntry_copy_to_ml(const GDBusErrorEntry *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gio.DBusErrorEntry");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, Val_int(ptr->error_code));
  ml_check_non_null(ptr->dbus_error_name, "Gio.DBusErrorEntry.dbus_error_name");
  Store_field(result, 1, caml_copy_string(ptr->dbus_error_name));
  CAMLreturn(result);
}

GDBusErrorEntry *GDBusErrorEntry_from_ml(value val, GDBusErrorEntry *out) {
  *out = (GDBusErrorEntry){0};
  out->error_code = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Gio.DBusErrorEntry.error_code");
  out->dbus_error_name = g_strdup(String_val(Field(val, 1)));
  return out;
}

void GDBusErrorEntry_clear(GDBusErrorEntry *ptr) {
  g_free((gpointer)ptr->dbus_error_name);
}

#endif

#if GLIB_CHECK_VERSION(2,26,0)


#else


#endif
