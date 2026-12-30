/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrInt */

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

value PangoAttrInt_copy_to_ml(const PangoAttrInt *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrInt");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(1, 0);
  Store_field(result, 0, Val_int(ptr->value));
  CAMLreturn(result);
}

PangoAttrInt *PangoAttrInt_from_ml(value val, PangoAttrInt *out) {
  *out = (PangoAttrInt){0};
  out->value = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Pango.AttrInt.value");
  return out;
}

value PangoAttrInt_adopt_to_ml(const PangoAttrInt *ptr) {
  value result = PangoAttrInt_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoAttrInt *PangoAttrInt_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoAttrInt_val(val), sizeof(PangoAttrInt));
}


