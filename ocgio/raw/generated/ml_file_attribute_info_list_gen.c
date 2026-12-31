/* GENERATED CODE - DO NOT EDIT */
/* C bindings for FileAttributeInfoList */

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

value GFileAttributeInfoList_adopt_to_ml(const GFileAttributeInfoList *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_file_attribute_info_list_get_type(), ptr);
}

value GFileAttributeInfoList_copy_to_ml(const GFileAttributeInfoList *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(g_file_attribute_info_list_get_type(), g_boxed_copy(g_file_attribute_info_list_get_type(), ptr));
}

GFileAttributeInfoList *GFileAttributeInfoList_copy_from_ml(value val) {
  return g_boxed_copy(g_file_attribute_info_list_get_type(), GFileAttributeInfoList_val(val));
}



CAMLexport CAMLprim value ml_g_file_attribute_info_list_new(value unit)
{
CAMLparam1(unit);

GFileAttributeInfoList *obj = g_file_attribute_info_list_new();

CAMLreturn(GFileAttributeInfoList_adopt_to_ml(obj));
}
CAMLexport CAMLprim value ml_g_file_attribute_info_list_ref(value self)
{
CAMLparam1(self);

GFileAttributeInfoList* result = g_file_attribute_info_list_ref(GFileAttributeInfoList_val(self));
CAMLreturn(GFileAttributeInfoList_adopt_to_ml(result));
}

CAMLexport CAMLprim value ml_g_file_attribute_info_list_lookup(value self, value arg1)
{
CAMLparam2(self, arg1);

const GFileAttributeInfo* result = g_file_attribute_info_list_lookup(GFileAttributeInfoList_val(self), String_val(arg1));
CAMLreturn(GFileAttributeInfo_copy_to_ml(result));
}

CAMLexport CAMLprim value ml_g_file_attribute_info_list_dup(value self)
{
CAMLparam1(self);

GFileAttributeInfoList* result = g_file_attribute_info_list_dup(GFileAttributeInfoList_val(self));
CAMLreturn(GFileAttributeInfoList_adopt_to_ml(result));
}

CAMLexport CAMLprim value ml_g_file_attribute_info_list_add(value self, value arg1, value arg2, value arg3)
{
CAMLparam4(self, arg1, arg2, arg3);

g_file_attribute_info_list_add(GFileAttributeInfoList_val(self), String_val(arg1), GioFileAttributeType_val(arg2), GioFileAttributeInfoFlags_val(arg3));
CAMLreturn(Val_unit);
}

GType g_file_attribute_info_list_get_type (void);


CAMLprim value ml_gio_file_attribute_info_list_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(g_file_attribute_info_list_get_type()));
}

CAMLprim value ml_gio_file_attribute_info_list_field_get_infos(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const GFileAttributeInfoList *ptr = GFileAttributeInfoList_val(self);
  int length = ptr->infos == NULL ? 0 : MAX(0, (int)ptr->n_infos);
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, GFileAttributeInfo_copy_to_ml(&ptr->infos[i]));
  result = item;
  CAMLreturn(result);
}
