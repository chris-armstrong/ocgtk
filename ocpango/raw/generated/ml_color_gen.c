/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Color */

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

value PangoColor_copy_to_ml(const PangoColor *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.Color");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(3, 0);
  Store_field(result, 0, Val_uint16(ptr->red));
  Store_field(result, 1, Val_uint16(ptr->green));
  Store_field(result, 2, Val_uint16(ptr->blue));
  CAMLreturn(result);
}

PangoColor *PangoColor_from_ml(value val, PangoColor *out) {
  *out = (PangoColor){
    .red = UInt16_val(Field(val, 0)),
    .green = UInt16_val(Field(val, 1)),
    .blue = UInt16_val(Field(val, 2)),
  };
  return out;
}

value PangoColor_adopt_to_ml(const PangoColor *ptr) {
  value result = PangoColor_copy_to_ml(ptr);
  g_boxed_free(pango_color_get_type(), (gpointer)ptr);
  return result;
}

PangoColor *PangoColor_copy_from_ml(value val) {
  return g_boxed_copy(pango_color_get_type(), PangoColor_val(val));
}



#if PANGO_VERSION_CHECK(1,16,0)

CAMLexport CAMLprim value ml_pango_color_to_string(value self)
{
CAMLparam1(self);

char* result = pango_color_to_string(PangoColor_val(self));
CAMLreturn(copy_string_g_free(result));
}

#else

CAMLexport CAMLprim value ml_pango_color_to_string(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Color requires Pango >= 1.16");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,46,0)

CAMLexport CAMLprim value ml_pango_color_parse_with_alpha(value arg1)
{
CAMLparam1(arg1);
PangoColor *instance = &(PangoColor){0};
guint16 out1 = 0;

gboolean result = pango_color_parse_with_alpha(instance, &out1, String_val(arg1));

CAMLlocal1(ret);
    if (!result) CAMLreturn(Val_none);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, PangoColor_copy_to_ml(instance));
    Store_field(ret, 1, Val_uint16(out1));
    CAMLreturn(Val_some(ret));
}

#else

CAMLexport CAMLprim value ml_pango_color_parse_with_alpha(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("Color requires Pango >= 1.46");
return Val_unit;
}
#endif

CAMLexport CAMLprim value ml_pango_color_parse(value arg1)
{
CAMLparam1(arg1);
PangoColor *instance = &(PangoColor){0};

gboolean result = pango_color_parse(instance, String_val(arg1));

CAMLlocal1(ret);
    if (!result) CAMLreturn(Val_none);
    ret = PangoColor_copy_to_ml(instance);
    CAMLreturn(Val_some(ret));
}

GType pango_color_get_type (void);


CAMLprim value ml_pango_color_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_color_get_type()));
}

CAMLprim value ml_pango_color_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(PangoColor_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, pango_color_get_type())));
}

CAMLprim value ml_pango_color_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(pango_color_get_type(), PangoColor_val(val)));
}

CAMLprim value ml_pango_color_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  PangoColor *target = ml_closure_boxed_arg(argv, pos, pango_color_get_type());
  *target = *PangoColor_val(val);
  CAMLreturn(Val_unit);
}
