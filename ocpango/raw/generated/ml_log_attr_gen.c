/* GENERATED CODE - DO NOT EDIT */
/* C bindings for LogAttr */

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

value PangoLogAttr_adopt_to_ml(const PangoLogAttr *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value PangoLogAttr_copy_to_ml(const PangoLogAttr *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(PangoLogAttr)));
}

PangoLogAttr *PangoLogAttr_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoLogAttr_val(val), sizeof(PangoLogAttr));
}


