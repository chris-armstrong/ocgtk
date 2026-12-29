/* GENERATED CODE - DO NOT EDIT */
/* C bindings for ContentFormatsBuilder */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gdk/gdk.h>
/* Include library-specific type conversions and forward declarations */
#include "gdk_decls.h"

value GdkContentFormatsBuilder_adopt_to_ml(const GdkContentFormatsBuilder *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gdk_content_formats_builder_get_type(), ptr);
}

value GdkContentFormatsBuilder_copy_to_ml(const GdkContentFormatsBuilder *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gdk_content_formats_builder_get_type(), g_boxed_copy(gdk_content_formats_builder_get_type(), ptr));
}

GdkContentFormatsBuilder *GdkContentFormatsBuilder_copy_from_ml(value val) {
  return g_boxed_copy(gdk_content_formats_builder_get_type(), GdkContentFormatsBuilder_val(val));
}



CAMLexport CAMLprim value ml_gdk_content_formats_builder_new(value unit)
{
CAMLparam1(unit);

GdkContentFormatsBuilder *obj = gdk_content_formats_builder_new();

CAMLreturn(GdkContentFormatsBuilder_adopt_to_ml(obj));
}
CAMLexport CAMLprim value ml_gdk_content_formats_builder_to_formats(value self)
{
CAMLparam1(self);

GdkContentFormats* result = gdk_content_formats_builder_to_formats(GdkContentFormatsBuilder_val(self));
CAMLreturn(GdkContentFormats_adopt_to_ml(result));
}

CAMLexport CAMLprim value ml_gdk_content_formats_builder_ref(value self)
{
CAMLparam1(self);

GdkContentFormatsBuilder* result = gdk_content_formats_builder_ref(GdkContentFormatsBuilder_val(self));
CAMLreturn(GdkContentFormatsBuilder_copy_to_ml(result));
}

CAMLexport CAMLprim value ml_gdk_content_formats_builder_add_mime_type(value self, value arg1)
{
CAMLparam2(self, arg1);

gdk_content_formats_builder_add_mime_type(GdkContentFormatsBuilder_val(self), String_val(arg1));
CAMLreturn(Val_unit);
}

CAMLexport CAMLprim value ml_gdk_content_formats_builder_add_gtype(value self, value arg1)
{
CAMLparam2(self, arg1);

gdk_content_formats_builder_add_gtype(GdkContentFormatsBuilder_val(self), GType_val(arg1));
CAMLreturn(Val_unit);
}

CAMLexport CAMLprim value ml_gdk_content_formats_builder_add_formats(value self, value arg1)
{
CAMLparam2(self, arg1);

gdk_content_formats_builder_add_formats(GdkContentFormatsBuilder_val(self), GdkContentFormats_val(arg1));
CAMLreturn(Val_unit);
}

GType gdk_content_formats_builder_get_type (void);


CAMLprim value ml_gdk_content_formats_builder_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gdk_content_formats_builder_get_type()));
}
