/* GENERATED CODE - DO NOT EDIT */
/* C bindings for DBusAnnotationInfo */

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
value GDBusAnnotationInfo_adopt_to_ml(const GDBusAnnotationInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_dbus_annotation_info_get_type(), ptr);
}

value GDBusAnnotationInfo_copy_to_ml(const GDBusAnnotationInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_dbus_annotation_info_get_type(), g_boxed_copy(g_dbus_annotation_info_get_type(), ptr));
}

GDBusAnnotationInfo *GDBusAnnotationInfo_copy_from_ml(value val) {
  return g_boxed_copy(g_dbus_annotation_info_get_type(), GDBusAnnotationInfo_val(val));
}

#endif

#if GLIB_CHECK_VERSION(2,26,0)


CAMLexport CAMLprim value ml_g_dbus_annotation_info_ref(value self)
{
CAMLparam1(self);

GDBusAnnotationInfo* result = g_dbus_annotation_info_ref(GDBusAnnotationInfo_val(self));
CAMLreturn(GDBusAnnotationInfo_adopt_to_ml(result));
}

GType g_dbus_annotation_info_get_type (void);


CAMLprim value ml_gio_d_bus_annotation_info_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(g_dbus_annotation_info_get_type()));
}

CAMLprim value ml_gio_d_bus_annotation_info_field_get_key(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const GDBusAnnotationInfo *ptr = GDBusAnnotationInfo_val(self);
  ml_check_non_null(ptr->key, "Gio.DBusAnnotationInfo.key");
  result = caml_copy_string(ptr->key);
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_annotation_info_field_get_value(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const GDBusAnnotationInfo *ptr = GDBusAnnotationInfo_val(self);
  ml_check_non_null(ptr->value, "Gio.DBusAnnotationInfo.value");
  result = caml_copy_string(ptr->value);
  CAMLreturn(result);
}

CAMLprim value ml_gio_d_bus_annotation_info_field_get_annotations(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GDBusAnnotationInfo *ptr = GDBusAnnotationInfo_val(self);
  int length = 0;
  while (ptr->annotations != NULL && ptr->annotations[length] != NULL) length++;
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GDBusAnnotationInfo_copy_to_ml(ptr->annotations[i]));
  result = item;
  CAMLreturn(result);
}

#else


CAMLexport CAMLprim value ml_g_dbus_annotation_info_ref(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusAnnotationInfo requires GLib >= 2.26");
return Val_unit;
}


CAMLexport CAMLprim value ml_gio_d_bus_annotation_info_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("DBusAnnotationInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_annotation_info_field_get_key(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusAnnotationInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_annotation_info_field_get_value(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusAnnotationInfo requires GLib >= 2.26");
return Val_unit;
}

CAMLexport CAMLprim value ml_gio_d_bus_annotation_info_field_get_annotations(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("DBusAnnotationInfo requires GLib >= 2.26");
return Val_unit;
}

#endif
