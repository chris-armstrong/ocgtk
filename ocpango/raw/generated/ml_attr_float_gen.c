/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrFloat */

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

value PangoAttrFloat_copy_to_ml(const PangoAttrFloat *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrFloat");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(1 * Double_wosize, Double_array_tag);
  Store_double_flat_field(result, 0, ptr->value);
  CAMLreturn(result);
}

PangoAttrFloat *PangoAttrFloat_from_ml(value val, PangoAttrFloat *out) {
  *out = (PangoAttrFloat){
    .value = Double_flat_field(val, 0),
  };
  return out;
}

value PangoAttrFloat_adopt_to_ml(const PangoAttrFloat *ptr) {
  value result = PangoAttrFloat_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoAttrFloat *PangoAttrFloat_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoAttrFloat_val(val), sizeof(PangoAttrFloat));
}


