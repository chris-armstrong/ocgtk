/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Attribute */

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

value PangoAttribute_adopt_to_ml(const PangoAttribute *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_attribute_get_type(), ptr);
}

value PangoAttribute_copy_to_ml(const PangoAttribute *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_attribute_get_type(), g_boxed_copy(pango_attribute_get_type(), ptr));
}

PangoAttribute *PangoAttribute_copy_from_ml(value val) {
  return g_boxed_copy(pango_attribute_get_type(), PangoAttribute_val(val));
}



#if PANGO_VERSION_CHECK(1,20,0)

CAMLexport CAMLprim value ml_pango_attribute_init(value self, value arg1)
{
CAMLparam2(self, arg1);

pango_attribute_init(PangoAttribute_val(self), PangoAttrClass_val(arg1));
CAMLreturn(Val_unit);
}

#else

CAMLexport CAMLprim value ml_pango_attribute_init(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Attribute requires Pango >= 1.20");
return Val_unit;
}
#endif

CAMLexport CAMLprim value ml_pango_attribute_equal(value self, value arg1)
{
CAMLparam2(self, arg1);

gboolean result = pango_attribute_equal(PangoAttribute_val(self), PangoAttribute_val(arg1));
CAMLreturn(Val_bool(result));
}

GType pango_attribute_get_type (void);


CAMLprim value ml_pango_attribute_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_attribute_get_type()));
}
