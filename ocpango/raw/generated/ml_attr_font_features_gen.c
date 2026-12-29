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
value PangoAttrFontFeatures_adopt_to_ml(const PangoAttrFontFeatures *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}

#endif

#if PANGO_VERSION_CHECK(1,38,0)


#else


#endif
