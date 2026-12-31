/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Analysis */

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

value PangoAnalysis_copy_to_ml(const PangoAnalysis *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.Analysis");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(6, 0);
  Store_field(result, 0, ptr->font ? caml_alloc_some(Val_PangoFont(ml_object_ref(ptr->font))) : Val_none);
  Store_field(result, 1, Val_uint8(ptr->level));
  Store_field(result, 2, Val_uint8(ptr->gravity));
#if PANGO_VERSION_CHECK(1,16,0)
  Store_field(result, 3, Val_uint8(ptr->flags));
#else
  Store_field(result, 3, Val_uint8(0));
#endif
#if PANGO_VERSION_CHECK(1,18,0)
  Store_field(result, 4, Val_uint8(ptr->script));
#else
  Store_field(result, 4, Val_uint8(0));
#endif
  Store_field(result, 5, ptr->language ? caml_alloc_some(PangoLanguage_copy_to_ml(ptr->language)) : Val_none);
  CAMLreturn(result);
}

PangoAnalysis *PangoAnalysis_from_ml(value val, PangoAnalysis *out) {
  *out = (PangoAnalysis){
    .font = Option_val(Field(val, 0), PangoFont_val, NULL),
    .level = UInt8_val(Field(val, 1)),
    .gravity = UInt8_val(Field(val, 2)),
#if PANGO_VERSION_CHECK(1,16,0)
    .flags = UInt8_val(Field(val, 3)),
#endif
#if PANGO_VERSION_CHECK(1,18,0)
    .script = UInt8_val(Field(val, 4)),
#endif
    .language = Option_val(Field(val, 5), PangoLanguage_val, NULL),
  };
  return out;
}

void PangoAnalysis_clear(PangoAnalysis *ptr) {
}


