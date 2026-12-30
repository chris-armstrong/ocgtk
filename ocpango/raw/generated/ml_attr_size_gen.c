/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrSize */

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

value PangoAttrSize_copy_to_ml(const PangoAttrSize *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrSize");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, Val_int(ptr->size));
  Store_field(result, 1, Val_bool(ptr->absolute));
  CAMLreturn(result);
}

PangoAttrSize *PangoAttrSize_from_ml(value val, PangoAttrSize *out) {
  *out = (PangoAttrSize){0};
  out->size = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Pango.AttrSize.size");
  out->absolute = Bool_val(Field(val, 1));
  return out;
}

value PangoAttrSize_adopt_to_ml(const PangoAttrSize *ptr) {
  value result = PangoAttrSize_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoAttrSize *PangoAttrSize_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoAttrSize_val(val), sizeof(PangoAttrSize));
}


