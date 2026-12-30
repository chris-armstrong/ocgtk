/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrLanguage */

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

value PangoAttrLanguage_copy_to_ml(const PangoAttrLanguage *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrLanguage");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(1, 0);
  Store_field(result, 0, ptr->value ? caml_alloc_some(PangoLanguage_copy_to_ml(ptr->value)) : Val_none);
  CAMLreturn(result);
}

PangoAttrLanguage *PangoAttrLanguage_from_ml(value val, PangoAttrLanguage *out) {
  *out = (PangoAttrLanguage){
    .value = Option_val(Field(val, 0), PangoLanguage_val, NULL),
  };
  return out;
}

void PangoAttrLanguage_clear(PangoAttrLanguage *ptr) {
}


