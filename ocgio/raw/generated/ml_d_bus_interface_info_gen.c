/* GENERATED CODE - DO NOT EDIT */
/* C bindings for DBusInterfaceInfo */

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
value GDBusInterfaceInfo_adopt_to_ml(const GDBusInterfaceInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_dbus_interface_info_get_type(), ptr);
}

value GDBusInterfaceInfo_copy_to_ml(const GDBusInterfaceInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_dbus_interface_info_get_type(), g_boxed_copy(g_dbus_interface_info_get_type(), ptr));
}

GDBusInterfaceInfo *GDBusInterfaceInfo_copy_from_ml(value val) {
  return g_boxed_copy(g_dbus_interface_info_get_type(), GDBusInterfaceInfo_val(val));
}

#endif

#if GLIB_CHECK_VERSION(2,26,0)


CAMLexport CAMLprim value ml_g_dbus_interface_info_ref(value self)
{
CAMLparam1(self);

GDBusInterfaceInfo* result = g_dbus_interface_info_ref(GDBusInterfaceInfo_val(self));
CAMLreturn(GDBusInterfaceInfo_adopt_to_ml(result));
}

CAMLexport CAMLprim value ml_g_dbus_interface_info_lookup_signal(value self, value arg1)
{
CAMLparam2(self, arg1);

GDBusSignalInfo* result = g_dbus_interface_info_lookup_signal(GDBusInterfaceInfo_val(self), String_val(arg1));
CAMLreturn(Val_option(result, GDBusSignalInfo_copy_to_ml));
}

CAMLexport CAMLprim value ml_g_dbus_interface_info_lookup_property(value self, value arg1)
{
CAMLparam2(self, arg1);

GDBusPropertyInfo* result = g_dbus_interface_info_lookup_property(GDBusInterfaceInfo_val(self), String_val(arg1));
CAMLreturn(Val_option(result, GDBusPropertyInfo_copy_to_ml));
}

CAMLexport CAMLprim value ml_g_dbus_interface_info_lookup_method(value self, value arg1)
{
CAMLparam2(self, arg1);

GDBusMethodInfo* result = g_dbus_interface_info_lookup_method(GDBusInterfaceInfo_val(self), String_val(arg1));
CAMLreturn(Val_option(result, GDBusMethodInfo_copy_to_ml));
}

#if GLIB_CHECK_VERSION(2,30,0)

CAMLexport CAMLprim value ml_g_dbus_interface_info_cache_release(value self)
{
CAMLparam1(self);

g_dbus_interface_info_cache_release(GDBusInterfaceInfo_val(self));
CAMLreturn(Val_unit);
}

#else

CAMLexport CAMLprim value ml_g_dbus_interface_info_cache_release(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.30");
return Val_unit;
}
#endif

#if GLIB_CHECK_VERSION(2,30,0)

CAMLexport CAMLprim value ml_g_dbus_interface_info_cache_build(value self)
{
CAMLparam1(self);

g_dbus_interface_info_cache_build(GDBusInterfaceInfo_val(self));
CAMLreturn(Val_unit);
}

#else

CAMLexport CAMLprim value ml_g_dbus_interface_info_cache_build(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.30");
return Val_unit;
}
#endif

GType g_dbus_interface_info_get_type (void);


CAMLprim value ml_gio_d_bus_interface_info_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(g_dbus_interface_info_get_type()));
}

CAMLprim value ml_gio_d_bus_interface_info_field_get_name(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const GDBusInterfaceInfo *ptr = GDBusInterfaceInfo_val(self);
  ml_check_non_null(ptr->name, "Gio.DBusInterfaceInfo.name");
  result = caml_copy_string(ptr->name);
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_interface_info_field_get_methods(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusInterfaceInfo *ptr = GDBusInterfaceInfo_val(self);
  int length = 0;
  while (ptr->methods != NULL && ptr->methods[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusMethodInfo_copy_to_ml(ptr->methods[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_interface_info_field_get_signals(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusInterfaceInfo *ptr = GDBusInterfaceInfo_val(self);
  int length = 0;
  while (ptr->signals != NULL && ptr->signals[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusSignalInfo_copy_to_ml(ptr->signals[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_interface_info_field_get_properties(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusInterfaceInfo *ptr = GDBusInterfaceInfo_val(self);
  int length = 0;
  while (ptr->properties != NULL && ptr->properties[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusPropertyInfo_copy_to_ml(ptr->properties[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_interface_info_field_get_annotations(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusInterfaceInfo *ptr = GDBusInterfaceInfo_val(self);
  int length = 0;
  while (ptr->annotations != NULL && ptr->annotations[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusAnnotationInfo_copy_to_ml(ptr->annotations[i]));
  result = item;
  CAMLreturn(result);
}

#else


CAMLexport CAMLprim value ml_g_dbus_interface_info_cache_build(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_dbus_interface_info_cache_release(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_dbus_interface_info_lookup_method(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_dbus_interface_info_lookup_property(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_dbus_interface_info_lookup_signal(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_dbus_interface_info_ref(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_gio_d_bus_interface_info_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_interface_info_field_get_name(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_interface_info_field_get_methods(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_interface_info_field_get_signals(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_interface_info_field_get_properties(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_interface_info_field_get_annotations(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusInterfaceInfo requires GLib >= 2.26");
return Val_unit;
}

#endif
