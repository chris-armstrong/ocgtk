/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Simd4X4F */

#include <graphene.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <graphene-gobject.h>
/* Include library-specific type conversions and forward declarations */
#include "graphene_decls.h"

value graphene_simd4x4f_t_adopt_to_ml(const graphene_simd4x4f_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value graphene_simd4x4f_t_copy_to_ml(const graphene_simd4x4f_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ml_gir_record_dup(ptr, sizeof(graphene_simd4x4f_t)));
}

graphene_simd4x4f_t *graphene_simd4x4f_t_copy_from_ml(value val) {
  return ml_gir_record_dup(graphene_simd4x4f_t_val(val), sizeof(graphene_simd4x4f_t));
}


