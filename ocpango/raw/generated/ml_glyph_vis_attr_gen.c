/* GENERATED CODE - DO NOT EDIT */
/* C bindings for GlyphVisAttr */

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

value PangoGlyphVisAttr_copy_to_ml(const PangoGlyphVisAttr *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.GlyphVisAttr");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, Val_bool(ptr->is_cluster_start));
#if PANGO_VERSION_CHECK(1,50,0)
  Store_field(result, 1, Val_bool(ptr->is_color));
#else
  Store_field(result, 1, Val_false);
#endif
  CAMLreturn(result);
}

PangoGlyphVisAttr *PangoGlyphVisAttr_from_ml(value val, PangoGlyphVisAttr *out) {
  *out = (PangoGlyphVisAttr){0};
  out->is_cluster_start = Bool_val(Field(val, 0));
#if PANGO_VERSION_CHECK(1,50,0)
  out->is_color = Bool_val(Field(val, 1));
#endif
  return out;
}

value PangoGlyphVisAttr_adopt_to_ml(const PangoGlyphVisAttr *ptr) {
  value result = PangoGlyphVisAttr_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoGlyphVisAttr *PangoGlyphVisAttr_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoGlyphVisAttr_val(val), sizeof(PangoGlyphVisAttr));
}


