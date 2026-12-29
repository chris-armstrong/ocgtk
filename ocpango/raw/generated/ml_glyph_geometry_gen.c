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

value PangoGlyphGeometry_adopt_to_ml(const PangoGlyphGeometry *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value PangoGlyphGeometry_copy_to_ml(const PangoGlyphGeometry *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(PangoGlyphGeometry)));
}

PangoGlyphGeometry *PangoGlyphGeometry_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoGlyphGeometry_val(val), sizeof(PangoGlyphGeometry));
}


