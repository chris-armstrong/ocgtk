/* GENERATED CODE - DO NOT EDIT */
/* C bindings for DBusNodeInfo */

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
value GDBusNodeInfo_adopt_to_ml(const GDBusNodeInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_dbus_node_info_get_type(), ptr);
}

value GDBusNodeInfo_copy_to_ml(const GDBusNodeInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_dbus_node_info_get_type(), g_boxed_copy(g_dbus_node_info_get_type(), ptr));
}

GDBusNodeInfo *GDBusNodeInfo_copy_from_ml(value val) {
  return g_boxed_copy(g_dbus_node_info_get_type(), GDBusNodeInfo_val(val));
}

#endif

#if GLIB_CHECK_VERSION(2,26,0)


CAMLexport CAMLprim value ml_g_dbus_node_info_new_for_xml(value arg1)
{
CAMLparam1(arg1);
GError *error = NULL;
    
GDBusNodeInfo *obj = g_dbus_node_info_new_for_xml(String_val(arg1), &error);

if (error == NULL) CAMLreturn(Res_Ok(GDBusNodeInfo_adopt_to_ml(obj))); else CAMLreturn(Res_Error(Val_GError(error)));
}
CAMLexport CAMLprim value ml_g_dbus_node_info_ref(value self)
{
CAMLparam1(self);

GDBusNodeInfo* result = g_dbus_node_info_ref(GDBusNodeInfo_val(self));
CAMLreturn(GDBusNodeInfo_adopt_to_ml(result));
}

CAMLexport CAMLprim value ml_g_dbus_node_info_lookup_interface(value self, value arg1)
{
CAMLparam2(self, arg1);

GDBusInterfaceInfo* result = g_dbus_node_info_lookup_interface(GDBusNodeInfo_val(self), String_val(arg1));
CAMLreturn(Val_option(result, GDBusInterfaceInfo_copy_to_ml));
}

GType g_dbus_node_info_get_type (void);


CAMLprim value ml_gio_d_bus_node_info_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(g_dbus_node_info_get_type()));
}

CAMLprim value ml_gio_d_bus_node_info_field_get_path(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const GDBusNodeInfo *ptr = GDBusNodeInfo_val(self);
  result = ptr->path ? caml_alloc_some(caml_copy_string(ptr->path)) : Val_none;
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_node_info_field_get_interfaces(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusNodeInfo *ptr = GDBusNodeInfo_val(self);
  int length = 0;
  while (ptr->interfaces != NULL && ptr->interfaces[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusInterfaceInfo_copy_to_ml(ptr->interfaces[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_node_info_field_get_nodes(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusNodeInfo *ptr = GDBusNodeInfo_val(self);
  int length = 0;
  while (ptr->nodes != NULL && ptr->nodes[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusNodeInfo_copy_to_ml(ptr->nodes[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_node_info_field_get_annotations(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusNodeInfo *ptr = GDBusNodeInfo_val(self);
  int length = 0;
  while (ptr->annotations != NULL && ptr->annotations[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusAnnotationInfo_copy_to_ml(ptr->annotations[i]));
  result = item;
  CAMLreturn(result);
}

#else


CAMLexport CAMLprim value ml_g_dbus_node_info_new_for_xml(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("DBusNodeInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_dbus_node_info_lookup_interface(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("DBusNodeInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_dbus_node_info_ref(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusNodeInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_gio_d_bus_node_info_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("DBusNodeInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_node_info_field_get_path(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusNodeInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_node_info_field_get_interfaces(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusNodeInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_node_info_field_get_nodes(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusNodeInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_node_info_field_get_annotations(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusNodeInfo requires GLib >= 2.26");
return Val_unit;
}

#endif
