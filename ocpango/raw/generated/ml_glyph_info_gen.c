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

value PangoGlyphInfo_adopt_to_ml(const PangoGlyphInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value PangoGlyphInfo_copy_to_ml(const PangoGlyphInfo *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(PangoGlyphInfo)));
}

PangoGlyphInfo *PangoGlyphInfo_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoGlyphInfo_val(val), sizeof(PangoGlyphInfo));
}


