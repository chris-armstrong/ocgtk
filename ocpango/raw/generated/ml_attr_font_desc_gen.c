/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrFontDesc */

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

value PangoAttrFontDesc_copy_to_ml(const PangoAttrFontDesc *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrFontDesc");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(1, 0);
  ml_check_non_null(ptr->desc, "Pango.AttrFontDesc.desc");
  Store_field(result, 0, PangoFontDescription_copy_to_ml(ptr->desc));
  CAMLreturn(result);
}

PangoAttrFontDesc *PangoAttrFontDesc_from_ml(value val, PangoAttrFontDesc *out) {
  *out = (PangoAttrFontDesc){0};
  out->desc = PangoFontDescription_val(Field(val, 0));
  return out;
}

void PangoAttrFontDesc_clear(PangoAttrFontDesc *ptr) {
}


