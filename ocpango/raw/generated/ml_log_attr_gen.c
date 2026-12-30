/* GENERATED CODE - DO NOT EDIT */
/* C bindings for LogAttr */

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

value PangoLogAttr_copy_to_ml(const PangoLogAttr *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.LogAttr");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(15, 0);
  Store_field(result, 0, Val_bool(ptr->is_line_break));
  Store_field(result, 1, Val_bool(ptr->is_mandatory_break));
  Store_field(result, 2, Val_bool(ptr->is_char_break));
  Store_field(result, 3, Val_bool(ptr->is_white));
  Store_field(result, 4, Val_bool(ptr->is_cursor_position));
  Store_field(result, 5, Val_bool(ptr->is_word_start));
  Store_field(result, 6, Val_bool(ptr->is_word_end));
  Store_field(result, 7, Val_bool(ptr->is_sentence_boundary));
  Store_field(result, 8, Val_bool(ptr->is_sentence_start));
  Store_field(result, 9, Val_bool(ptr->is_sentence_end));
  Store_field(result, 10, Val_bool(ptr->backspace_deletes_character));
#if PANGO_VERSION_CHECK(1,18,0)
  Store_field(result, 11, Val_bool(ptr->is_expandable_space));
#else
  Store_field(result, 11, Val_false);
#endif
#if PANGO_VERSION_CHECK(1,22,0)
  Store_field(result, 12, Val_bool(ptr->is_word_boundary));
#else
  Store_field(result, 12, Val_false);
#endif
#if PANGO_VERSION_CHECK(1,50,0)
  Store_field(result, 13, Val_bool(ptr->break_inserts_hyphen));
#else
  Store_field(result, 13, Val_false);
#endif
#if PANGO_VERSION_CHECK(1,50,0)
  Store_field(result, 14, Val_bool(ptr->break_removes_preceding));
#else
  Store_field(result, 14, Val_false);
#endif
  CAMLreturn(result);
}

PangoLogAttr *PangoLogAttr_from_ml(value val, PangoLogAttr *out) {
  *out = (PangoLogAttr){0};
  out->is_line_break = Bool_val(Field(val, 0));
  out->is_mandatory_break = Bool_val(Field(val, 1));
  out->is_char_break = Bool_val(Field(val, 2));
  out->is_white = Bool_val(Field(val, 3));
  out->is_cursor_position = Bool_val(Field(val, 4));
  out->is_word_start = Bool_val(Field(val, 5));
  out->is_word_end = Bool_val(Field(val, 6));
  out->is_sentence_boundary = Bool_val(Field(val, 7));
  out->is_sentence_start = Bool_val(Field(val, 8));
  out->is_sentence_end = Bool_val(Field(val, 9));
  out->backspace_deletes_character = Bool_val(Field(val, 10));
#if PANGO_VERSION_CHECK(1,18,0)
  out->is_expandable_space = Bool_val(Field(val, 11));
#endif
#if PANGO_VERSION_CHECK(1,22,0)
  out->is_word_boundary = Bool_val(Field(val, 12));
#endif
#if PANGO_VERSION_CHECK(1,50,0)
  out->break_inserts_hyphen = Bool_val(Field(val, 13));
#endif
#if PANGO_VERSION_CHECK(1,50,0)
  out->break_removes_preceding = Bool_val(Field(val, 14));
#endif
  return out;
}

value PangoLogAttr_adopt_to_ml(const PangoLogAttr *ptr) {
  value result = PangoLogAttr_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

PangoLogAttr *PangoLogAttr_copy_from_ml(value val) {
  return ml_gir_record_dup(PangoLogAttr_val(val), sizeof(PangoLogAttr));
}


