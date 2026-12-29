/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Glyph */

#include <cairo-gobject.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <cairo-gobject.h>
/* Include library-specific type conversions and forward declarations */
#include "cairo_decls.h"

#if CAIRO_VERSION >= CAIRO_VERSION_ENCODE(1,18,0)
value cairo_glyph_t_adopt_to_ml(const cairo_glyph_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(cairo_gobject_glyph_get_type(), ptr);
}

value cairo_glyph_t_copy_to_ml(const cairo_glyph_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(cairo_gobject_glyph_get_type(), g_boxed_copy(cairo_gobject_glyph_get_type(), ptr));
}

cairo_glyph_t *cairo_glyph_t_copy_from_ml(value val) {
  return g_boxed_copy(cairo_gobject_glyph_get_type(), cairo_glyph_t_val(val));
}

#endif

#if CAIRO_VERSION >= CAIRO_VERSION_ENCODE(1,18,0)


GType cairo_gobject_glyph_get_type (void);


CAMLprim value ml_cairo_glyph_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(cairo_gobject_glyph_get_type()));
}

#else


CAMLexport CAMLprim value ml_cairo_glyph_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("Glyph requires Cairo >= 1.18");
return Val_unit;
}

#endif
