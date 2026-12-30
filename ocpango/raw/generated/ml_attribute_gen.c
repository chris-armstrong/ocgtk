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

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_string(value self)
{
CAMLparam1(self);

PangoAttrString* result = pango_attribute_as_string(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrString_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_string(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_size(value self)
{
CAMLparam1(self);

PangoAttrSize* result = pango_attribute_as_size(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrSize_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_size(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_shape(value self)
{
CAMLparam1(self);

PangoAttrShape* result = pango_attribute_as_shape(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrShape_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_shape(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_language(value self)
{
CAMLparam1(self);

PangoAttrLanguage* result = pango_attribute_as_language(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrLanguage_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_language(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_int(value self)
{
CAMLparam1(self);

PangoAttrInt* result = pango_attribute_as_int(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrInt_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_int(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_font_features(value self)
{
CAMLparam1(self);

PangoAttrFontFeatures* result = pango_attribute_as_font_features(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrFontFeatures_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_font_features(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_font_desc(value self)
{
CAMLparam1(self);

PangoAttrFontDesc* result = pango_attribute_as_font_desc(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrFontDesc_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_font_desc(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_float(value self)
{
CAMLparam1(self);

PangoAttrFloat* result = pango_attribute_as_float(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrFloat_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_float(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_attribute_as_color(value self)
{
CAMLparam1(self);

PangoAttrColor* result = pango_attribute_as_color(PangoAttribute_val(self));
CAMLreturn(Val_option(result, PangoAttrColor_copy_to_ml));
}

#else

CAMLexport CAMLprim value ml_pango_attribute_as_color(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Attribute requires Pango >= 1.50");
return Val_unit;
}
#endif

GType pango_attribute_get_type (void);


CAMLprim value ml_pango_attribute_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_attribute_get_type()));
}

CAMLprim value ml_pango_attribute_field_get_start_index(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoAttribute *ptr = PangoAttribute_val(self);
  result = Val_int(ptr->start_index);
  CAMLreturn(result);
}

CAMLprim value ml_pango_attribute_field_set_start_index(value self, value val)
{
  CAMLparam2(self, val);
  PangoAttribute *ptr = PangoAttribute_val(self);
  ptr->start_index = ml_int_in_range(val, 0, G_MAXUINT, "Pango.Attribute.start_index");
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_attribute_field_get_end_index(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const PangoAttribute *ptr = PangoAttribute_val(self);
  result = Val_int(ptr->end_index);
  CAMLreturn(result);
}

CAMLprim value ml_pango_attribute_field_set_end_index(value self, value val)
{
  CAMLparam2(self, val);
  PangoAttribute *ptr = PangoAttribute_val(self);
  ptr->end_index = ml_int_in_range(val, 0, G_MAXUINT, "Pango.Attribute.end_index");
  CAMLreturn(Val_unit);
}

CAMLprim value ml_pango_attribute_field_copy(value self)
{
  CAMLparam1(self);
  CAMLreturn(PangoAttribute_copy_to_ml(PangoAttribute_val(self)));
}
