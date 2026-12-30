/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrShape */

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

value PangoAttrShape_copy_to_ml(const PangoAttrShape *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrShape");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, PangoRectangle_copy_to_ml(&ptr->ink_rect));
  Store_field(result, 1, PangoRectangle_copy_to_ml(&ptr->logical_rect));
  CAMLreturn(result);
}

PangoAttrShape *PangoAttrShape_from_ml(value val, PangoAttrShape *out) {
  *out = (PangoAttrShape){0};
  out->ink_rect = *PangoRectangle_val(Field(val, 0));
  out->logical_rect = *PangoRectangle_val(Field(val, 1));
  return out;
}

value PangoAttrShape_adopt_to_ml(const PangoAttrShape *ptr) {
  value result = PangoAttrShape_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoAttrShape *PangoAttrShape_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoAttrShape_val(val), sizeof(PangoAttrShape));
}


