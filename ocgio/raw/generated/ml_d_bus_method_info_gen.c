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

CAMLprim value ml_gio_d_bus_method_info_field_get_name(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const GDBusMethodInfo *ptr = GDBusMethodInfo_val(self);
  ml_check_non_null(ptr->name, "Gio.DBusMethodInfo.name");
  result = caml_copy_string(ptr->name);
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_method_info_field_get_in_args(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusMethodInfo *ptr = GDBusMethodInfo_val(self);
  int length = 0;
  while (ptr->in_args != NULL && ptr->in_args[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusArgInfo_copy_to_ml(ptr->in_args[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_method_info_field_get_out_args(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusMethodInfo *ptr = GDBusMethodInfo_val(self);
  int length = 0;
  while (ptr->out_args != NULL && ptr->out_args[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusArgInfo_copy_to_ml(ptr->out_args[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_method_info_field_get_annotations(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusMethodInfo *ptr = GDBusMethodInfo_val(self);
  int length = 0;
  while (ptr->annotations != NULL && ptr->annotations[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusAnnotationInfo_copy_to_ml(ptr->annotations[i]));
  result = item;
  CAMLreturn(result);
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

CAMLexport CAMLprim value ml_gio_d_bus_method_info_field_get_name(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusMethodInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_method_info_field_get_in_args(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusMethodInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_method_info_field_get_out_args(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusMethodInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_method_info_field_get_annotations(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusMethodInfo requires GLib >= 2.26");
return Val_unit;
}

#endif
