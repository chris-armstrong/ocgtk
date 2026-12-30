/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Point3D */

#include <graphene.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <graphene-gobject.h>
/* Include library-specific type conversions and forward declarations */
#include "graphene_decls.h"

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)
value graphene_point3d_t_copy_to_ml(const graphene_point3d_t *ptr) {
  if (ptr == NULL) ml_raise_null_record("Graphene.Point3D");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(3 * Double_wosize, Double_array_tag);
  Store_double_flat_field(result, 0, ptr->x);
  Store_double_flat_field(result, 1, ptr->y);
  Store_double_flat_field(result, 2, ptr->z);
  CAMLreturn(result);
}

graphene_point3d_t *graphene_point3d_t_from_ml(value val, graphene_point3d_t *out) {
  *out = (graphene_point3d_t){0};
  out->x = Double_flat_field(val, 0);
  out->y = Double_flat_field(val, 1);
  out->z = Double_flat_field(val, 2);
  return out;
}

value graphene_point3d_t_adopt_to_ml(const graphene_point3d_t *ptr) {
  value result = graphene_point3d_t_copy_to_ml(ptr);
  g_boxed_free(graphene_point3d_get_type(), (gpointer)ptr);
  return result;
}

graphene_point3d_t *graphene_point3d_t_copy_from_ml(value val) {
  return g_boxed_copy(graphene_point3d_get_type(), graphene_point3d_t_val(val));
}

#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)


CAMLexport CAMLprim value ml_graphene_point3d_to_vec3(value self)
{
CAMLparam1(self);
graphene_vec3_t out1 = {0};

graphene_point3d_to_vec3(graphene_point3d_t_val(self), &out1);
CAMLreturn(graphene_vec3_t_copy_to_ml(&out1));
}

CAMLexport CAMLprim value ml_graphene_point3d_scale(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_point3d_t out2 = {0};

graphene_point3d_scale(graphene_point3d_t_val(self), Double_val(arg1), &out2);
CAMLreturn(graphene_point3d_t_copy_to_ml(&out2));
}

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,4,0)

CAMLexport CAMLprim value ml_graphene_point3d_normalize_viewport(value self, value arg1, value arg2, value arg3)
{
CAMLparam4(self, arg1, arg2, arg3);
graphene_point3d_t out4 = {0};

graphene_point3d_normalize_viewport(graphene_point3d_t_val(self), graphene_rect_t_val(arg1), Double_val(arg2), Double_val(arg3), &out4);
CAMLreturn(graphene_point3d_t_copy_to_ml(&out4));
}

#else

CAMLexport CAMLprim value ml_graphene_point3d_normalize_viewport(value self, value arg1, value arg2, value arg3)
{
CAMLparam4(self, arg1, arg2, arg3);
(void)self;
(void)arg1;
(void)arg2;
(void)arg3;
caml_failwith("Point3D requires Graphene >= 1.4");
return Val_unit;
}
#endif

CAMLexport CAMLprim value ml_graphene_point3d_normalize(value self)
{
CAMLparam1(self);
graphene_point3d_t out1 = {0};

graphene_point3d_normalize(graphene_point3d_t_val(self), &out1);
CAMLreturn(graphene_point3d_t_copy_to_ml(&out1));
}

CAMLexport CAMLprim value ml_graphene_point3d_near(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

bool result = graphene_point3d_near(graphene_point3d_t_val(self), graphene_point3d_t_val(arg1), Double_val(arg2));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_graphene_point3d_length(value self)
{
CAMLparam1(self);

float result = graphene_point3d_length(graphene_point3d_t_val(self));
CAMLreturn(caml_copy_double(result));
}

CAMLexport CAMLprim value ml_graphene_point3d_interpolate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
graphene_point3d_t out3 = {0};

graphene_point3d_interpolate(graphene_point3d_t_val(self), graphene_point3d_t_val(arg1), Double_val(arg2), &out3);
CAMLreturn(graphene_point3d_t_copy_to_ml(&out3));
}

CAMLexport CAMLprim value ml_graphene_point3d_init_from_vec3(value arg1)
{
CAMLparam1(arg1);
graphene_point3d_t *instance = &(graphene_point3d_t){0};

graphene_point3d_init_from_vec3(instance, graphene_vec3_t_val(arg1));
CAMLreturn(graphene_point3d_t_copy_to_ml(instance));
}

CAMLexport CAMLprim value ml_graphene_point3d_init_from_point(value arg1)
{
CAMLparam1(arg1);
graphene_point3d_t *instance = &(graphene_point3d_t){0};

graphene_point3d_init_from_point(instance, graphene_point3d_t_val(arg1));
CAMLreturn(graphene_point3d_t_copy_to_ml(instance));
}

CAMLexport CAMLprim value ml_graphene_point3d_init(value arg1, value arg2, value arg3)
{
CAMLparam3(arg1, arg2, arg3);
graphene_point3d_t *instance = &(graphene_point3d_t){0};

graphene_point3d_init(instance, Double_val(arg1), Double_val(arg2), Double_val(arg3));
CAMLreturn(graphene_point3d_t_copy_to_ml(instance));
}

CAMLexport CAMLprim value ml_graphene_point3d_equal(value self, value arg1)
{
CAMLparam2(self, arg1);

bool result = graphene_point3d_equal(graphene_point3d_t_val(self), graphene_point3d_t_val(arg1));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_graphene_point3d_dot(value self, value arg1)
{
CAMLparam2(self, arg1);

float result = graphene_point3d_dot(graphene_point3d_t_val(self), graphene_point3d_t_val(arg1));
CAMLreturn(caml_copy_double(result));
}

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,4,0)

CAMLexport CAMLprim value ml_graphene_point3d_distance(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec3_t out2 = {0};

float result = graphene_point3d_distance(graphene_point3d_t_val(self), graphene_point3d_t_val(arg1), &out2);
CAMLlocal1(ret);
    ret = caml_alloc(2, 0);
    Store_field(ret, 0, caml_copy_double(result));
    Store_field(ret, 1, graphene_vec3_t_copy_to_ml(&out2));
    CAMLreturn(ret);
}

#else

CAMLexport CAMLprim value ml_graphene_point3d_distance(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Point3D requires Graphene >= 1.4");
return Val_unit;
}
#endif

CAMLexport CAMLprim value ml_graphene_point3d_cross(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_point3d_t out2 = {0};

graphene_point3d_cross(graphene_point3d_t_val(self), graphene_point3d_t_val(arg1), &out2);
CAMLreturn(graphene_point3d_t_copy_to_ml(&out2));
}

GType graphene_point3d_get_type (void);


CAMLprim value ml_graphene_point3_d_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(graphene_point3d_get_type()));
}

CAMLprim value ml_graphene_point3_d_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(graphene_point3d_t_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, graphene_point3d_get_type())));
}

CAMLprim value ml_graphene_point3_d_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(graphene_point3d_get_type(), graphene_point3d_t_val(val)));
}

CAMLprim value ml_graphene_point3_d_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  graphene_point3d_t *target = ml_closure_boxed_arg(argv, pos, graphene_point3d_get_type());
  *target = *graphene_point3d_t_val(val);
  CAMLreturn(Val_unit);
}

#else


CAMLexport CAMLprim value ml_graphene_point3d_cross(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_distance(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_dot(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_equal(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_init(value arg1, value arg2, value arg3)
{
CAMLparam3(arg1, arg2, arg3);
(void)arg1;
(void)arg2;
(void)arg3;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_init_from_point(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_init_from_vec3(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_interpolate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_length(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_near(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_normalize(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_normalize_viewport(value self, value arg1, value arg2, value arg3)
{
CAMLparam4(self, arg1, arg2, arg3);
(void)self;
(void)arg1;
(void)arg2;
(void)arg3;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_scale(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3d_to_vec3(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_point3_d_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}

CAMLexport CAMLprim value ml_graphene_point3_d_of_value(value gvalue)
{
CAMLparam1(gvalue);
(void)gvalue;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}

CAMLexport CAMLprim value ml_graphene_point3_d_to_value(value val)
{
CAMLparam1(val);
(void)val;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}

CAMLexport CAMLprim value ml_graphene_point3_d_set_closure_arg(value argv, value pos, value val)
{
CAMLparam3(argv, pos, val);
(void)argv;
(void)pos;
(void)val;
caml_failwith("Point3D requires Graphene >= 1.0");
return Val_unit;
}

#endif
