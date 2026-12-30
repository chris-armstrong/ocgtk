/* GENERATED CODE - DO NOT EDIT */
/* C bindings for GlyphInfo */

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

value PangoGlyphInfo_copy_to_ml(const PangoGlyphInfo *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.GlyphInfo");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(3, 0);
  Store_field(result, 0, Val_int(ptr->glyph));
  Store_field(result, 1, PangoGlyphGeometry_copy_to_ml(&ptr->geometry));
  Store_field(result, 2, PangoGlyphVisAttr_copy_to_ml(&ptr->attr));
  CAMLreturn(result);
}

PangoGlyphInfo *PangoGlyphInfo_from_ml(value val, PangoGlyphInfo *out) {
  *out = (PangoGlyphInfo){0};
  out->glyph = ml_int_in_range(Field(val, 0), 0, G_MAXUINT32, "Pango.GlyphInfo.glyph");
  out->geometry = *PangoGlyphGeometry_val(Field(val, 1));
  out->attr = *PangoGlyphVisAttr_val(Field(val, 2));
  return out;
}

value PangoGlyphInfo_adopt_to_ml(const PangoGlyphInfo *ptr) {
  value result = PangoGlyphInfo_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoGlyphInfo *PangoGlyphInfo_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoGlyphInfo_val(val), sizeof(PangoGlyphInfo));
}


