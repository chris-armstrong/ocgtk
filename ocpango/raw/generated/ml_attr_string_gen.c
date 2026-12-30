/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrString */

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

value PangoAttrString_copy_to_ml(const PangoAttrString *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrString");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(1, 0);
  ml_check_non_null(ptr->value, "Pango.AttrString.value");
  Store_field(result, 0, caml_copy_string(ptr->value));
  CAMLreturn(result);
}

PangoAttrString *PangoAttrString_from_ml(value val, PangoAttrString *out) {
  *out = (PangoAttrString){0};
  out->value = g_strdup(String_val(Field(val, 0)));
  return out;
}

void PangoAttrString_clear(PangoAttrString *ptr) {
  g_free((gpointer)ptr->value);
}


