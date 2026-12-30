/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AttrFontFeatures */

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

#if PANGO_VERSION_CHECK(1,38,0)
value PangoAttrFontFeatures_copy_to_ml(const PangoAttrFontFeatures *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.AttrFontFeatures");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(1, 0);
  ml_check_non_null(ptr->features, "Pango.AttrFontFeatures.features");
  Store_field(result, 0, caml_copy_string(ptr->features));
  CAMLreturn(result);
}

PangoAttrFontFeatures *PangoAttrFontFeatures_from_ml(value val, PangoAttrFontFeatures *out) {
  *out = (PangoAttrFontFeatures){0};
  out->features = g_strdup(String_val(Field(val, 0)));
  return out;
}

void PangoAttrFontFeatures_clear(PangoAttrFontFeatures *ptr) {
  g_free((gpointer)ptr->features);
}

#endif

#if PANGO_VERSION_CHECK(1,38,0)


#else


#endif
