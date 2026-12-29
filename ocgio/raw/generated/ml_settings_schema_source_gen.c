/* GENERATED CODE - DO NOT EDIT */
/* C bindings for SettingsSchemaSource */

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

#if GLIB_CHECK_VERSION(2,32,0)
value GSettingsSchemaSource_adopt_to_ml(const GSettingsSchemaSource *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_settings_schema_source_get_type(), ptr);
}

value GSettingsSchemaSource_copy_to_ml(const GSettingsSchemaSource *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_settings_schema_source_get_type(), g_boxed_copy(g_settings_schema_source_get_type(), ptr));
}

GSettingsSchemaSource *GSettingsSchemaSource_copy_from_ml(value val) {
  return g_boxed_copy(g_settings_schema_source_get_type(), GSettingsSchemaSource_val(val));
}

#endif

#if GLIB_CHECK_VERSION(2,32,0)


CAMLexport CAMLprim value ml_g_settings_schema_source_new_from_directory(value arg1, value arg2, value arg3)
{
CAMLparam3(arg1, arg2, arg3);
GError *error = NULL;
    
GSettingsSchemaSource *obj = g_settings_schema_source_new_from_directory(String_val(arg1), Option_val(arg2, GSettingsSchemaSource_val, NULL), Bool_val(arg3), &error);

if (error == NULL) CAMLreturn(Res_Ok(GSettingsSchemaSource_adopt_to_ml(obj))); else CAMLreturn(Res_Error(Val_GError(error)));
}
CAMLexport CAMLprim value ml_g_settings_schema_source_ref(value self)
{
CAMLparam1(self);

GSettingsSchemaSource* result = g_settings_schema_source_ref(GSettingsSchemaSource_val(self));
CAMLreturn(GSettingsSchemaSource_adopt_to_ml(result));
}

CAMLexport CAMLprim value ml_g_settings_schema_source_lookup(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

GSettingsSchema* result = g_settings_schema_source_lookup(GSettingsSchemaSource_val(self), String_val(arg1), Bool_val(arg2));
CAMLreturn(Val_option(result, GSettingsSchema_adopt_to_ml));
}

GType g_settings_schema_source_get_type (void);


CAMLprim value ml_gio_settings_schema_source_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(g_settings_schema_source_get_type()));
}

#else


CAMLexport CAMLprim value ml_g_settings_schema_source_new_from_directory(value arg1, value arg2, value arg3)
{
CAMLparam3(arg1, arg2, arg3);
(void)arg1;
(void)arg2;
(void)arg3;
caml_failwith("SettingsSchemaSource requires GLib >= 2.32");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_settings_schema_source_lookup(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("SettingsSchemaSource requires GLib >= 2.32");
return Val_unit;
}


CAMLexport CAMLprim value ml_g_settings_schema_source_ref(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("SettingsSchemaSource requires GLib >= 2.32");
return Val_unit;
}


CAMLexport CAMLprim value ml_gio_settings_schema_source_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("SettingsSchemaSource requires GLib >= 2.32");
return Val_unit;
}

#endif
