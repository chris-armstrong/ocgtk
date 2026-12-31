/* GENERATED CODE - DO NOT EDIT */
/* C bindings for GlyphItem */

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

value PangoGlyphItem_adopt_to_ml(const PangoGlyphItem *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_glyph_item_get_type(), ptr);
}

value PangoGlyphItem_copy_to_ml(const PangoGlyphItem *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_glyph_item_get_type(), g_boxed_copy(pango_glyph_item_get_type(), ptr));
}

PangoGlyphItem *PangoGlyphItem_copy_from_ml(value val) {
  return g_boxed_copy(pango_glyph_item_get_type(), PangoGlyphItem_val(val));
}



#if PANGO_VERSION_CHECK(1,2,0)

CAMLexport CAMLprim value ml_pango_glyph_item_split(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

PangoGlyphItem* result = pango_glyph_item_split(PangoGlyphItem_val(self), String_val(arg1), Int_val(arg2));
CAMLreturn(Val_option(result, PangoGlyphItem_adopt_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_glyph_item_split(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("GlyphItem requires Pango >= 1.2");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,2,0)

CAMLexport CAMLprim value ml_pango_glyph_item_apply_attrs(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

CAMLlocal3(result, item, cell);
    GList* c_result = pango_glyph_item_apply_attrs(PangoGlyphItem_copy_from_ml(self), String_val(arg1), PangoAttrList_val(arg2));
Val_GSList_with(c_result, result, item, cell, PangoGlyphItem_adopt_to_ml((gpointer)_tmp->data));
    g_slist_free(c_result);
    CAMLreturn(result);
}

#else

CAMLexport CAMLprim value ml_pango_glyph_item_apply_attrs(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("GlyphItem requires Pango >= 1.2");
return Val_unit;
}
#endif

GType pango_glyph_item_get_type (void);


CAMLprim value ml_pango_glyph_item_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_glyph_item_get_type()));
}

CAMLprim value ml_pango_glyph_item_field_get_item(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  ml_check_non_null(ptr->item, "Pango.GlyphItem.item");
  result = PangoItem_copy_to_ml(ptr->item);
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_field_set_item(value self, value val)
{
  CAMLparam2(self, val);
  PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  PangoItem *copy = PangoItem_copy_from_ml(val);
  if (ptr->item != NULL) g_boxed_free(pango_item_get_type(), (gpointer)ptr->item);
  ptr->item = copy;
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_glyph_item_field_get_glyphs(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  ml_check_non_null(ptr->glyphs, "Pango.GlyphItem.glyphs");
  result = PangoGlyphString_copy_to_ml(ptr->glyphs);
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_field_set_glyphs(value self, value val)
{
  CAMLparam2(self, val);
  PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  PangoGlyphString *copy = PangoGlyphString_copy_from_ml(val);
  if (ptr->glyphs != NULL) g_boxed_free(pango_glyph_string_get_type(), (gpointer)ptr->glyphs);
  ptr->glyphs = copy;
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_glyph_item_field_get_y_offset(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  (void)ptr;
#if PANGO_VERSION_CHECK(1,50,0)
  result = Val_int(ptr->y_offset);
#else
  result = Val_long(0);
#endif
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_field_set_y_offset(value self, value val)
{
  CAMLparam2(self, val);
  PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  (void)ptr;
#if PANGO_VERSION_CHECK(1,50,0)
  ptr->y_offset = ml_int_in_range(val, G_MININT, G_MAXINT, "Pango.GlyphItem.y_offset");
#endif
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_glyph_item_field_get_start_x_offset(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  (void)ptr;
#if PANGO_VERSION_CHECK(1,50,0)
  result = Val_int(ptr->start_x_offset);
#else
  result = Val_long(0);
#endif
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_field_set_start_x_offset(value self, value val)
{
  CAMLparam2(self, val);
  PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  (void)ptr;
#if PANGO_VERSION_CHECK(1,50,0)
  ptr->start_x_offset = ml_int_in_range(val, G_MININT, G_MAXINT, "Pango.GlyphItem.start_x_offset");
#endif
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_glyph_item_field_get_end_x_offset(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  (void)ptr;
#if PANGO_VERSION_CHECK(1,50,0)
  result = Val_int(ptr->end_x_offset);
#else
  result = Val_long(0);
#endif
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_item_field_set_end_x_offset(value self, value val)
{
  CAMLparam2(self, val);
  PangoGlyphItem *ptr = PangoGlyphItem_val(self);
  (void)ptr;
#if PANGO_VERSION_CHECK(1,50,0)
  ptr->end_x_offset = ml_int_in_range(val, G_MININT, G_MAXINT, "Pango.GlyphItem.end_x_offset");
#endif
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_glyph_item_field_copy(value self)
{
  CAMLparam1(self);
  CAMLreturn(PangoGlyphItem_copy_to_ml(PangoGlyphItem_val(self)));
}

CAMLprim value ml_pango_glyph_item_field_zero(value unit)
{
  CAMLparam1(unit);
  PangoGlyphItem zero = {0};
  CAMLreturn(PangoGlyphItem_copy_to_ml(&zero));
}
