/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Rectangle */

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

value PangoRectangle_adopt_to_ml(const PangoRectangle *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value PangoRectangle_copy_to_ml(const PangoRectangle *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(PangoRectangle)));
}

PangoRectangle *PangoRectangle_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoRectangle_val(val), sizeof(PangoRectangle));
}


