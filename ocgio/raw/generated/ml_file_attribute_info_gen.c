/* GENERATED CODE - DO NOT EDIT */
/* C bindings for FileAttributeInfo */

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

value GFileAttributeInfo_copy_to_ml(const GFileAttributeInfo *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gio.FileAttributeInfo");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(3, 0);
  ml_check_non_null(ptr->name, "Gio.FileAttributeInfo.name");
  Store_field(result, 0, caml_copy_string(ptr->name));
  Store_field(result, 1, Val_GioFileAttributeType(ptr->type));
  Store_field(result, 2, Val_GioFileAttributeInfoFlags(ptr->flags));
  CAMLreturn(result);
}

GFileAttributeInfo *GFileAttributeInfo_from_ml(value val, GFileAttributeInfo *out) {
  *out = (GFileAttributeInfo){0};
  out->type = GioFileAttributeType_val(Field(val, 1));
  out->flags = GioFileAttributeInfoFlags_val(Field(val, 2));
  out->name = g_strdup(String_val(Field(val, 0)));
  return out;
}

void GFileAttributeInfo_clear(GFileAttributeInfo *ptr) {
  g_free((gpointer)ptr->name);
}


