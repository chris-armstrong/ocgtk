/* GENERATED CODE - DO NOT EDIT */
/* C bindings for ScriptIter */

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

value PangoScriptIter_adopt_to_ml(const PangoScriptIter *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_script_iter_get_type(), ptr);
}

value PangoScriptIter_copy_to_ml(const PangoScriptIter *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_script_iter_get_type(), g_boxed_copy(pango_script_iter_get_type(), ptr));
}

PangoScriptIter *PangoScriptIter_copy_from_ml(value val) {
  return g_boxed_copy(pango_script_iter_get_type(), PangoScriptIter_val(val));
}



#if PANGO_VERSION_CHECK(1,4,0)

CAMLexport CAMLprim value ml_pango_script_iter_new(value arg1, value arg2)
{
CAMLparam2(arg1, arg2);

PangoScriptIter *obj = pango_script_iter_new(String_val(arg1), Int_val(arg2));

CAMLreturn(PangoScriptIter_adopt_to_ml(obj));
}
#else

CAMLexport CAMLprim value ml_pango_script_iter_new(value arg1, value arg2)
{
CAMLparam2(arg1, arg2);
(void)arg1;
(void)arg2;
caml_failwith("ScriptIter requires Pango >= 1.4");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,4,0)

CAMLexport CAMLprim value ml_pango_script_iter_next(value self)
{
CAMLparam1(self);

gboolean result = pango_script_iter_next(PangoScriptIter_val(self));
CAMLreturn(Val_bool(result));
}

#else

CAMLexport CAMLprim value ml_pango_script_iter_next(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("ScriptIter requires Pango >= 1.4");
return Val_unit;
}
#endif

GType pango_script_iter_get_type (void);


CAMLprim value ml_pango_script_iter_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_script_iter_get_type()));
}
