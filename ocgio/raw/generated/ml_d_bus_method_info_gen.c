/* GENERATED CODE - DO NOT EDIT */
/* C bindings for DBusMethodInfo */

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
value GDBusMethodInfo_adopt_to_ml(const GDBusMethodInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_dbus_method_info_get_type(), ptr);
}

value GDBusMethodInfo_copy_to_ml(const GDBusMethodInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_dbus_method_info_get_type(), g_boxed_copy(g_dbus_method_info_get_type(), ptr));
}

GDBusMethodInfo *GDBusMethodInfo_copy_from_ml(value val) {
  return g_boxed_copy(g_dbus_method_info_get_type(), GDBusMethodInfo_val(val));
}

#endif

#if GLIB_CHECK_VERSION(2,26,0)


CAMLexport CAMLprim value ml_g_dbus_method_info_ref(value self)
{
CAMLparam1(self);

GDBusMethodInfo* result = g_dbus_method_info_ref(GDBusMethodInfo_val(self));
CAMLreturn(GDBusMethodInfo_adopt_to_ml(result));
}

GType g_dbus_method_info_get_type (void);


CAMLprim value ml_gio_d_bus_method_info_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(g_dbus_method_info_get_type()));
}

#else


CAMLexport CAMLprim value ml_g_dbus_method_info_ref(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusMethodInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_gio_d_bus_method_info_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("DBusMethodInfo requires GLib >= 2.26");
return Val_unit;
}

#endif
