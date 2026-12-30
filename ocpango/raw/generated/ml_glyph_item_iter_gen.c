/* GENERATED CODE - DO NOT EDIT */
/* C bindings for GlyphItemIter */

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

#if PANGO_VERSION_CHECK(1,22,0)
value PangoGlyphItemIter_adopt_to_ml(const PangoGlyphItemIter *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_glyph_item_iter_get_type(), ptr);
}

value PangoGlyphItemIter_copy_to_ml(const PangoGlyphItemIter *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_glyph_item_iter_get_type(), g_boxed_copy(pango_glyph_item_iter_get_type(), ptr));
}

PangoGlyphItemIter *PangoGlyphItemIter_copy_from_ml(value val) {
  return g_boxed_copy(pango_glyph_item_iter_get_type(), PangoGlyphItemIter_val(val));
}

#endif

#if PANGO_VERSION_CHECK(1,22,0)


CAMLexport CAMLprim value ml_pango_glyph_item_iter_prev_cluster(value self)
{
CAMLparam1(self);

gboolean result = pango_glyph_item_iter_prev_cluster(PangoGlyphItemIter_val(self));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_next_cluster(value self)
{
CAMLparam1(self);

gboolean result = pango_glyph_item_iter_next_cluster(PangoGlyphItemIter_val(self));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_init_start(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

gboolean result = pango_glyph_item_iter_init_start(PangoGlyphItemIter_val(self), PangoGlyphItem_val(arg1), String_val(arg2));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_init_end(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

gboolean result = pango_glyph_item_iter_init_end(PangoGlyphItemIter_val(self), PangoGlyphItem_val(arg1), String_val(arg2));
CAMLreturn(Val_bool(result));
}

GType pango_glyph_item_iter_get_type (void);


CAMLprim value ml_pango_glyph_item_iter_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_glyph_item_iter_get_type()));
}

CAMLprim value ml_pango_glyph_item_iter_field_get_start_glyph(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItemIter *ptr = PangoGlyphItemIter_val(self);
  result = Val_int(ptr->start_glyph);
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_iter_field_get_start_index(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItemIter *ptr = PangoGlyphItemIter_val(self);
  result = Val_int(ptr->start_index);
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_iter_field_get_start_char(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItemIter *ptr = PangoGlyphItemIter_val(self);
  result = Val_int(ptr->start_char);
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_iter_field_get_end_glyph(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItemIter *ptr = PangoGlyphItemIter_val(self);
  result = Val_int(ptr->end_glyph);
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_iter_field_get_end_index(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItemIter *ptr = PangoGlyphItemIter_val(self);
  result = Val_int(ptr->end_index);
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_iter_field_get_end_char(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItemIter *ptr = PangoGlyphItemIter_val(self);
  result = Val_int(ptr->end_char);
  CAMLreturn(result);
}

#else


CAMLexport CAMLprim value ml_pango_glyph_item_iter_init_end(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_glyph_item_iter_init_start(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_glyph_item_iter_next_cluster(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_glyph_item_iter_prev_cluster(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_glyph_item_iter_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_field_get_start_glyph(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_field_get_start_index(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_field_get_start_char(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_field_get_end_glyph(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_field_get_end_index(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_glyph_item_iter_field_get_end_char(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphItemIter requires Pango >= 1.22");
return Val_unit;
}

#endif
