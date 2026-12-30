/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Matrix */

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

#if PANGO_VERSION_CHECK(1,6,0)
value PangoMatrix_copy_to_ml(const PangoMatrix *ptr) {
  if (ptr == NULL) ml_raise_null_record("Pango.Matrix");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(6 * Double_wosize, Double_array_tag);
  Store_double_flat_field(result, 0, ptr->xx);
  Store_double_flat_field(result, 1, ptr->xy);
  Store_double_flat_field(result, 2, ptr->yx);
  Store_double_flat_field(result, 3, ptr->yy);
  Store_double_flat_field(result, 4, ptr->x0);
  Store_double_flat_field(result, 5, ptr->y0);
  CAMLreturn(result);
}

PangoMatrix *PangoMatrix_from_ml(value val, PangoMatrix *out) {
  *out = (PangoMatrix){0};
  out->xx = Double_flat_field(val, 0);
  out->xy = Double_flat_field(val, 1);
  out->yx = Double_flat_field(val, 2);
  out->yy = Double_flat_field(val, 3);
  out->x0 = Double_flat_field(val, 4);
  out->y0 = Double_flat_field(val, 5);
  return out;
}

value PangoMatrix_adopt_to_ml(const PangoMatrix *ptr) {
  value result = PangoMatrix_copy_to_ml(ptr);
  g_boxed_free(pango_matrix_get_type(), (gpointer)ptr);
  return result;
}

PangoMatrix *PangoMatrix_copy_from_ml(value val) {
  return g_boxed_copy(pango_matrix_get_type(), PangoMatrix_val(val));
}

#endif

#if PANGO_VERSION_CHECK(1,6,0)


CAMLexport CAMLprim value ml_pango_matrix_translate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
PangoMatrix *instance = PangoMatrix_val(self);

pango_matrix_translate(instance, Double_val(arg1), Double_val(arg2));
CAMLreturn(PangoMatrix_copy_to_ml(instance));
}

#if PANGO_VERSION_CHECK(1,16,0)

CAMLexport CAMLprim value ml_pango_matrix_transform_rectangle(value self, value arg1)
{
CAMLparam2(self, arg1);
PangoRectangle inout1_val = *PangoRectangle_val(arg1);
PangoRectangle *inout1 = &inout1_val;

pango_matrix_transform_rectangle(PangoMatrix_val(self), inout1);
CAMLreturn(PangoRectangle_copy_to_ml(inout1));
}

#else

CAMLexport CAMLprim value ml_pango_matrix_transform_rectangle(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Matrix requires Pango >= 1.16");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,16,0)

CAMLexport CAMLprim value ml_pango_matrix_transform_point(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
double inout1 = Double_val(arg1);
double inout2 = Double_val(arg2);

pango_matrix_transform_point(PangoMatrix_val(self), &inout1, &inout2);
CAMLlocal1(ret);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, caml_copy_double(inout1));
    Store_field(ret, 1, caml_copy_double(inout2));
    CAMLreturn(ret);
}

#else

CAMLexport CAMLprim value ml_pango_matrix_transform_point(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Matrix requires Pango >= 1.16");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,16,0)

CAMLexport CAMLprim value ml_pango_matrix_transform_pixel_rectangle(value self, value arg1)
{
CAMLparam2(self, arg1);
PangoRectangle inout1_val = *PangoRectangle_val(arg1);
PangoRectangle *inout1 = &inout1_val;

pango_matrix_transform_pixel_rectangle(PangoMatrix_val(self), inout1);
CAMLreturn(PangoRectangle_copy_to_ml(inout1));
}

#else

CAMLexport CAMLprim value ml_pango_matrix_transform_pixel_rectangle(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Matrix requires Pango >= 1.16");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,16,0)

CAMLexport CAMLprim value ml_pango_matrix_transform_distance(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
double inout1 = Double_val(arg1);
double inout2 = Double_val(arg2);

pango_matrix_transform_distance(PangoMatrix_val(self), &inout1, &inout2);
CAMLlocal1(ret);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, caml_copy_double(inout1));
    Store_field(ret, 1, caml_copy_double(inout2));
    CAMLreturn(ret);
}

#else

CAMLexport CAMLprim value ml_pango_matrix_transform_distance(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Matrix requires Pango >= 1.16");
return Val_unit;
}
#endif

CAMLexport CAMLprim value ml_pango_matrix_scale(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
PangoMatrix *instance = PangoMatrix_val(self);

pango_matrix_scale(instance, Double_val(arg1), Double_val(arg2));
CAMLreturn(PangoMatrix_copy_to_ml(instance));
}

CAMLexport CAMLprim value ml_pango_matrix_rotate(value self, value arg1)
{
CAMLparam2(self, arg1);
PangoMatrix *instance = PangoMatrix_val(self);

pango_matrix_rotate(instance, Double_val(arg1));
CAMLreturn(PangoMatrix_copy_to_ml(instance));
}

#if PANGO_VERSION_CHECK(1,50,0)

CAMLexport CAMLprim value ml_pango_matrix_get_slant_ratio(value self)
{
CAMLparam1(self);

double result = pango_matrix_get_slant_ratio(PangoMatrix_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_pango_matrix_get_slant_ratio(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Matrix requires Pango >= 1.50");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,38,0)

CAMLexport CAMLprim value ml_pango_matrix_get_font_scale_factors(value self)
{
CAMLparam1(self);
double out1;
double out2;

pango_matrix_get_font_scale_factors(PangoMatrix_val(self), &out1, &out2);
CAMLlocal1(ret);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, caml_copy_double(out1));
    Store_field(ret, 1, caml_copy_double(out2));
    CAMLreturn(ret);
}

#else

CAMLexport CAMLprim value ml_pango_matrix_get_font_scale_factors(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Matrix requires Pango >= 1.38");
return Val_unit;
}
#endif

#if PANGO_VERSION_CHECK(1,12,0)

CAMLexport CAMLprim value ml_pango_matrix_get_font_scale_factor(value self)
{
CAMLparam1(self);

double result = pango_matrix_get_font_scale_factor(PangoMatrix_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_pango_matrix_get_font_scale_factor(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Matrix requires Pango >= 1.12");
return Val_unit;
}
#endif

CAMLexport CAMLprim value ml_pango_matrix_concat(value self, value arg1)
{
CAMLparam2(self, arg1);
PangoMatrix *instance = PangoMatrix_val(self);

pango_matrix_concat(instance, PangoMatrix_val(arg1));
CAMLreturn(PangoMatrix_copy_to_ml(instance));
}

GType pango_matrix_get_type (void);


CAMLprim value ml_pango_matrix_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(pango_matrix_get_type()));
}

CAMLprim value ml_pango_matrix_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(PangoMatrix_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, pango_matrix_get_type())));
}

CAMLprim value ml_pango_matrix_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(pango_matrix_get_type(), PangoMatrix_val(val)));
}

CAMLprim value ml_pango_matrix_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  PangoMatrix *target = ml_closure_boxed_arg(argv, pos, pango_matrix_get_type());
  *target = *PangoMatrix_val(val);
  CAMLreturn(Val_unit);
}

#else


CAMLexport CAMLprim value ml_pango_matrix_concat(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_get_font_scale_factor(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_get_font_scale_factors(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_get_slant_ratio(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_rotate(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_scale(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_transform_distance(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_transform_pixel_rectangle(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_transform_point(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_transform_rectangle(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_translate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}


CAMLexport CAMLprim value ml_pango_matrix_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_matrix_of_value(value gvalue)
{
CAMLparam1(gvalue);
(void)gvalue;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_matrix_to_value(value val)
{
CAMLparam1(val);
(void)val;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}

CAMLexport CAMLprim value ml_pango_matrix_set_closure_arg(value argv, value pos, value val)
{
CAMLparam3(argv, pos, val);
(void)argv;
(void)pos;
(void)val;
caml_failwith("Matrix requires Pango >= 1.6");
return Val_unit;
}

#endif
