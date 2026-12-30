/* GENERATED CODE - DO NOT EDIT */
/* C bindings for GlyphGeometry */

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

value PangoGlyphGeometry_copy_to_ml(const PangoGlyphGeometry *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.GlyphGeometry");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(3, 0);
  Store_field(result, 0, Val_int(ptr->width));
  Store_field(result, 1, Val_int(ptr->x_offset));
  Store_field(result, 2, Val_int(ptr->y_offset));
  CAMLreturn(result);
}

PangoGlyphGeometry *PangoGlyphGeometry_from_ml(value val, PangoGlyphGeometry *out) {
  *out = (PangoGlyphGeometry){0};
  out->width = ml_int_in_range(Field(val, 0), G_MININT32, G_MAXINT32, "Pango.GlyphGeometry.width");
  out->x_offset = ml_int_in_range(Field(val, 1), G_MININT32, G_MAXINT32, "Pango.GlyphGeometry.x_offset");
  out->y_offset = ml_int_in_range(Field(val, 2), G_MININT32, G_MAXINT32, "Pango.GlyphGeometry.y_offset");
  return out;
}

value PangoGlyphGeometry_adopt_to_ml(const PangoGlyphGeometry *ptr) {
  value result = PangoGlyphGeometry_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoGlyphGeometry *PangoGlyphGeometry_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoGlyphGeometry_val(val), sizeof(PangoGlyphGeometry));
}


