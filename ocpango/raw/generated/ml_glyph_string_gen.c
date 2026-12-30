/* GENERATED CODE - DO NOT EDIT */
/* C bindings for GlyphString */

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

value PangoGlyphString_adopt_to_ml(const PangoGlyphString *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_glyph_string_get_type(), ptr);
}

value PangoGlyphString_copy_to_ml(const PangoGlyphString *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(pango_glyph_string_get_type(), g_boxed_copy(pango_glyph_string_get_type(), ptr));
}

PangoGlyphString *PangoGlyphString_copy_from_ml(value val) {
  return g_boxed_copy(pango_glyph_string_get_type(), PangoGlyphString_val(val));
}



CAMLexport CAMLprim value ml_pango_glyph_string_new(value unit)
{
CAMLparam1(unit);

PangoGlyphString *obj = pango_glyph_string_new();

CAMLreturn(PangoGlyphString_adopt_to_ml(obj));
}
CAMLexport CAMLprim value ml_pango_glyph_string_x_to_index(value self, value arg1, value arg2, value arg3, value arg4)
{
CAMLparam5(self, arg1, arg2, arg3, arg4);
    PangoAnalysis c_arg3 = {0};
int out5;
int out6;

pango_glyph_string_x_to_index(PangoGlyphString_val(self), String_val(arg1), Int_val(arg2), PangoAnalysis_from_ml(arg3, &c_arg3), Int_val(arg4), &out5, &out6);
    PangoAnalysis_clear(&c_arg3);
CAMLlocal1(ret);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, Val_int(out5));
    Store_field(ret, 1, Val_int(out6));
    CAMLreturn(ret);
}

CAMLexport CAMLprim value ml_pango_glyph_string_set_size(value self, value arg1)
{
CAMLparam2(self, arg1);

pango_glyph_string_set_size(PangoGlyphString_val(self), Int_val(arg1));
CAMLreturn(Val_unit);
}

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_glyph_string_index_to_x_full_native(value self, value arg1, value arg2, value arg3, value arg4, value arg5, value arg6)
{
CAMLparam5(self, arg1, arg2, arg3, arg4);
CAMLxparam2(arg5, arg6);
    PangoAnalysis c_arg3 = {0};
int out7;

pango_glyph_string_index_to_x_full(PangoGlyphString_val(self), String_val(arg1), Int_val(arg2), PangoAnalysis_from_ml(arg3, &c_arg3), Option_val(arg4, PangoLogAttr_val, NULL), Int_val(arg5), Bool_val(arg6), &out7);
    PangoAnalysis_clear(&c_arg3);
CAMLreturn(Val_int(out7));}

CAMLexport CAMLprim value ml_pango_glyph_string_index_to_x_full_bytecode(value * argv, int argn)
{
return ml_pango_glyph_string_index_to_x_full_native(argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6]);
}

#else

CAMLexport CAMLprim value ml_pango_glyph_string_index_to_x_full_native(value self, value arg1, value arg2, value arg3, value arg4, value arg5, value arg6)
{
CAMLparam5(self, arg1, arg2, arg3, arg4);
CAMLxparam2(arg5, arg6);
(void)self;
(void)arg1;
(void)arg2;
(void)arg3;
(void)arg4;
(void)arg5;
(void)arg6;
caml_failwith("GlyphString requires Pango >= 1.50");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_glyph_string_index_to_x_full_bytecode(value * argv, int argn)
{
return ml_pango_glyph_string_index_to_x_full_native(argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6]);
}
#endif

CAMLexport CAMLprim value ml_pango_glyph_string_index_to_x_native(value self, value arg1, value arg2, value arg3, value arg4, value arg5)
{
CAMLparam5(self, arg1, arg2, arg3, arg4);
CAMLxparam1(arg5);
    PangoAnalysis c_arg3 = {0};
int out6;

pango_glyph_string_index_to_x(PangoGlyphString_val(self), String_val(arg1), Int_val(arg2), PangoAnalysis_from_ml(arg3, &c_arg3), Int_val(arg4), Bool_val(arg5), &out6);
    PangoAnalysis_clear(&c_arg3);
CAMLreturn(Val_int(out6));}

CAMLexport CAMLprim value ml_pango_glyph_string_index_to_x_bytecode(value * argv, int argn)
{
return ml_pango_glyph_string_index_to_x_native(argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if PANGO_VERSION_CHECK(1,14,0)

CAMLexport CAMLprim value ml_pango_glyph_string_get_width(value self)
{
CAMLparam1(self);

int result = pango_glyph_string_get_width(PangoGlyphString_val(self));
CAMLreturn(Val_int(result));
}

#else

CAMLexport CAMLprim value ml_pango_glyph_string_get_width(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("GlyphString requires Pango >= 1.14");
return Val_unit;
}
#endif

CAMLexport CAMLprim value ml_pango_glyph_string_extents_range(value self, value arg1, value arg2, value arg3)
{
CAMLparam4(self, arg1, arg2, arg3);
PangoRectangle out4 = {0};
PangoRectangle out5 = {0};

pango_glyph_string_extents_range(PangoGlyphString_val(self), Int_val(arg1), Int_val(arg2), PangoFont_val(arg3), &out4, &out5);
CAMLlocal1(ret);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, PangoRectangle_copy_to_ml(&out4));
    Store_field(ret, 1, PangoRectangle_copy_to_ml(&out5));
    CAMLreturn(ret);
}

CAMLexport CAMLprim value ml_pango_glyph_string_extents(value self, value arg1)
{
CAMLparam2(self, arg1);
PangoRectangle out2 = {0};
PangoRectangle out3 = {0};

pango_glyph_string_extents(PangoGlyphString_val(self), PangoFont_val(arg1), &out2, &out3);
CAMLlocal1(ret);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, PangoRectangle_copy_to_ml(&out2));
    Store_field(ret, 1, PangoRectangle_copy_to_ml(&out3));
    CAMLreturn(ret);
}

GType pango_glyph_string_get_type (void);


CAMLprim value ml_pango_glyph_string_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_glyph_string_get_type()));
}

CAMLprim value ml_pango_glyph_string_field_get_glyphs(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const PangoGlyphString *ptr = PangoGlyphString_val(self);
  int length = ptr->glyphs == NULL ? 0 : MAX(0, (int)ptr->num_glyphs);
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, PangoGlyphInfo_copy_to_ml(&ptr->glyphs[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_string_field_set_glyphs(value self, value val)
{
  CAMLparam2(self, val);
  PangoGlyphString *ptr = PangoGlyphString_val(self);
  int length = ptr->glyphs == NULL ? 0 : MAX(0, (int)ptr->num_glyphs);
  ml_check_array_length(val, length, "Pango.GlyphString.glyphs");
  for (int i = 0; i < length; i++) ptr->glyphs[i] = *PangoGlyphInfo_val(Field(val, i));
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_glyph_string_field_get_log_clusters(value self)
{
  CAMLparam1(self);
  CAMLlocal2(result, item);
  const PangoGlyphString *ptr = PangoGlyphString_val(self);
  int length = ptr->log_clusters == NULL ? 0 : MAX(0, (int)ptr->num_glyphs);
  item = caml_alloc(length, 0);
  for (int i = 0; i < length; i++) Store_field(item, i, Val_int(ptr->log_clusters[i]));
  result = item;
  CAMLreturn(result);
}

CAMLprim value ml_pango_glyph_string_field_copy(value self)
{
  CAMLparam1(self);
  CAMLreturn(PangoGlyphString_copy_to_ml(PangoGlyphString_val(self)));
}
