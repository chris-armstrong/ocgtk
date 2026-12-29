/* GENERATED CODE - DO NOT EDIT */
/* C bindings for IOSchedulerJob */

#include <gio/gio.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gio/gio.h>
/* Include library-specific type conversions and forward declarations */
#include "gio_decls.h"

value GIOSchedulerJob_adopt_to_ml(const GIOSchedulerJob *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

value GIOSchedulerJob_static_to_ml(const GIOSchedulerJob *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_static(ptr);
}


