/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Item */

#include <pango/pango.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <pango/pango.h>
/* Include library-specific type conversions and forward declarations */
#include "pango_decls.h"

value PangoItem_adopt_to_ml(const PangoItem *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_item_get_type(), ptr);
}

value PangoItem_copy_to_ml(const PangoItem *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_item_get_type(), g_boxed_copy(pango_item_get_type(), ptr));
}

PangoItem *PangoItem_copy_from_ml(value val) {
  return g_boxed_copy(pango_item_get_type(), PangoItem_val(val));
}



CAMLexport CAMLprim value ml_pango_item_new(value unit)
{
CAMLparam1(unit);

PangoItem *obj = pango_item_new();

CAMLreturn(ml_check_constructed(PangoItem_adopt_to_ml(obj), "pango_item_new"));
}
CAMLexport CAMLprim value ml_pango_item_split(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

PangoItem* result = pango_item_split(PangoItem_val(self), Int_val(arg1), Int_val(arg2));
CAMLreturn(PangoItem_adopt_to_ml(result));
}

#if PANGO_VERSION_CHECK(1,54,0)

CAMLexport CAMLprim value ml_pango_item_get_char_offset(value self)
{
CAMLparam1(self);

int result = pango_item_get_char_offset(PangoItem_val(self));
CAMLreturn(Val_int(result));
}

#else

CAMLexport CAMLprim value ml_pango_item_get_char_offset(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Item requires Pango >= 1.54");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,44,0)

CAMLexport CAMLprim value ml_pango_item_apply_attrs(value self, value arg1)
{
CAMLparam2(self, arg1);

pango_item_apply_attrs(PangoItem_val(self), PangoAttrIterator_val(arg1));
CAMLreturn(Val_unit);
}

#else

CAMLexport CAMLprim value ml_pango_item_apply_attrs(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Item requires Pango >= 1.44");
return Val_unit;
}
#endif

GType pango_item_get_type (void);


CAMLprim value ml_pango_item_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_item_get_type()));
}

CAMLprim value ml_pango_item_field_get_offset(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoItem *ptr = PangoItem_val(self);
  result = Val_int(ptr->offset);
  CAMLreturn(result);
}

CAMLprim value ml_pango_item_field_set_offset(value self, value val)
{
  CAMLparam2(self, val);
  PangoItem *ptr = PangoItem_val(self);
  ptr->offset = ml_int_in_range(val, G_MININT, G_MAXINT, "Pango.Item.offset");
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_item_field_get_length(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoItem *ptr = PangoItem_val(self);
  result = Val_int(ptr->length);
  CAMLreturn(result);
}

CAMLprim value ml_pango_item_field_set_length(value self, value val)
{
  CAMLparam2(self, val);
  PangoItem *ptr = PangoItem_val(self);
  ptr->length = ml_int_in_range(val, G_MININT, G_MAXINT, "Pango.Item.length");
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_item_field_get_num_chars(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoItem *ptr = PangoItem_val(self);
  result = Val_int(ptr->num_chars);
  CAMLreturn(result);
}

CAMLprim value ml_pango_item_field_set_num_chars(value self, value val)
{
  CAMLparam2(self, val);
  PangoItem *ptr = PangoItem_val(self);
  ptr->num_chars = ml_int_in_range(val, G_MININT, G_MAXINT, "Pango.Item.num_chars");
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_item_field_get_analysis(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoItem *ptr = PangoItem_val(self);
  result = PangoAnalysis_copy_to_ml(&ptr->analysis);
  CAMLreturn(result);
}

CAMLprim value ml_pango_item_field_copy(value self)
{
  CAMLparam1(self);
  CAMLreturn(PangoItem_copy_to_ml(PangoItem_val(self)));
}
