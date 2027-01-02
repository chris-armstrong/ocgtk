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

CAMLexport CAMLprim value ml_pango_script_iter_new(value arg1)
{
CAMLparam1(arg1);
ocgtk_owner *owner = ml_owner_of_copy(arg1);

PangoScriptIter *obj = pango_script_iter_new(ml_owner_ptr(owner), caml_string_length(arg1));

CAMLreturn(ml_check_constructed(ml_hold_owner(PangoScriptIter_adopt_to_ml(obj), owner), "pango_script_iter_new"));
}
#else

CAMLexport CAMLprim value ml_pango_script_iter_new(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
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
