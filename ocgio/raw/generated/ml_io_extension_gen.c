/* GENERATED CODE - DO NOT EDIT */
/* C bindings for IOExtension */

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

value GIOExtension_adopt_to_ml(const GIOExtension *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GIOExtension_static_to_ml(const GIOExtension *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_static(ptr);
}



CAMLexport CAMLprim value ml_g_io_extension_get_type(value self)
{
CAMLparam1(self);

GType result = g_io_extension_get_type(GIOExtension_val(self));
CAMLreturn(Val_GType(result));
}

CAMLexport CAMLprim value ml_g_io_extension_get_priority(value self)
{
CAMLparam1(self);

gint result = g_io_extension_get_priority(GIOExtension_val(self));
CAMLreturn(Val_int(result));
}

CAMLexport CAMLprim value ml_g_io_extension_get_name(value self)
{
CAMLparam1(self);

const char* result = g_io_extension_get_name(GIOExtension_val(self));
CAMLreturn(caml_copy_string(result));
}
