/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrColor */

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

value PangoAttrColor_copy_to_ml(const PangoAttrColor *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrColor");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(1, 0);
  Store_field(result, 0, PangoColor_copy_to_ml(&ptr->color));
  CAMLreturn(result);
}

PangoAttrColor *PangoAttrColor_from_ml(value val, PangoAttrColor *out) {
  *out = (PangoAttrColor){
    .color = *PangoColor_val(Field(val, 0)),
  };
  return out;
}

value PangoAttrColor_adopt_to_ml(const PangoAttrColor *ptr) {
  value result = PangoAttrColor_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoAttrColor *PangoAttrColor_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoAttrColor_val(val), sizeof(PangoAttrColor));
}


