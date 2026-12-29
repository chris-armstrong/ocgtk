/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Vec4 */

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

value graphene_vec4_t_adopt_to_ml(const graphene_vec4_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(graphene_vec4_get_type(), ptr);
}

value graphene_vec4_t_copy_to_ml(const graphene_vec4_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(graphene_vec4_get_type(), g_boxed_copy(graphene_vec4_get_type(), ptr));
}

graphene_vec4_t *graphene_vec4_t_copy_from_ml(value val) {
  return g_boxed_copy(graphene_vec4_get_type(), graphene_vec4_t_val(val));
}



#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_alloc(value unit)
{
CAMLparam1(unit);

graphene_vec4_t *obj = graphene_vec4_alloc();

CAMLreturn(graphene_vec4_t_adopt_to_ml(obj));
}
#else

CAMLexport CAMLprim value ml_graphene_vec4_alloc(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_to_float(value self)
{
CAMLparam1(self);
float out1[4];

graphene_vec4_to_float(graphene_vec4_t_val(self), out1);
    int out1_length = 4;
    CAMLlocal1(ml_out1);
    ml_out1 = caml_alloc(out1_length, 0);
    for (int i = 0; i < out1_length; i++) {
      Store_field(ml_out1, i, caml_copy_double(out1[i]));
    }

CAMLreturn(ml_out1);
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_to_float(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_subtract(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec4_t out2 = {0};

graphene_vec4_subtract(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1), &out2);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_subtract(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)

CAMLexport CAMLprim value ml_graphene_vec4_scale(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec4_t out2 = {0};

graphene_vec4_scale(graphene_vec4_t_val(self), Double_val(arg1), &out2);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_scale(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.2");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_normalize(value self)
{
CAMLparam1(self);
graphene_vec4_t out1 = {0};

graphene_vec4_normalize(graphene_vec4_t_val(self), &out1);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out1));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_normalize(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)

CAMLexport CAMLprim value ml_graphene_vec4_negate(value self)
{
CAMLparam1(self);
graphene_vec4_t out1 = {0};

graphene_vec4_negate(graphene_vec4_t_val(self), &out1);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out1));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_negate(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.2");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)

CAMLexport CAMLprim value ml_graphene_vec4_near(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

bool result = graphene_vec4_near(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1), Double_val(arg2));
CAMLreturn(Val_bool(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_near(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Vec4 requires Graphene >= 1.2");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_multiply(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec4_t out2 = {0};

graphene_vec4_multiply(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1), &out2);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_multiply(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_min(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec4_t out2 = {0};

graphene_vec4_min(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1), &out2);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_min(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_max(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec4_t out2 = {0};

graphene_vec4_max(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1), &out2);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_max(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_length(value self)
{
CAMLparam1(self);

float result = graphene_vec4_length(graphene_vec4_t_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_length(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,10,0)

CAMLexport CAMLprim value ml_graphene_vec4_interpolate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
graphene_vec4_t out3 = {0};

graphene_vec4_interpolate(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1), Double_val(arg2), &out3);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out3));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_interpolate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Vec4 requires Graphene >= 1.10");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_init_from_vec4(value self, value arg1)
{
CAMLparam2(self, arg1);

graphene_vec4_t* result = graphene_vec4_init_from_vec4(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1));
CAMLreturn(graphene_vec4_t_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_init_from_vec4(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_init_from_vec3(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

graphene_vec4_t* result = graphene_vec4_init_from_vec3(graphene_vec4_t_val(self), graphene_vec3_t_val(arg1), Double_val(arg2));
CAMLreturn(graphene_vec4_t_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_init_from_vec3(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_init_from_vec2(value self, value arg1, value arg2, value arg3)
{
CAMLparam4(self, arg1, arg2, arg3);

graphene_vec4_t* result = graphene_vec4_init_from_vec2(graphene_vec4_t_val(self), graphene_vec2_t_val(arg1), Double_val(arg2), Double_val(arg3));
CAMLreturn(graphene_vec4_t_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_init_from_vec2(value self, value arg1, value arg2, value arg3)
{
CAMLparam4(self, arg1, arg2, arg3);
(void)self;
(void)arg1;
(void)arg2;
(void)arg3;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_init_from_float(value self, value arg1)
{
CAMLparam2(self, arg1);
    int arg1_length = Wosize_val(arg1);
    float* c_arg1 = (float*)g_malloc(sizeof(float) * arg1_length);
    for (int i = 0; i < arg1_length; i++) {
      c_arg1[i] = Double_val(Field(arg1, i));
    }

graphene_vec4_t* result = graphene_vec4_init_from_float(graphene_vec4_t_val(self), c_arg1);
    g_free(c_arg1);
CAMLreturn(graphene_vec4_t_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_init_from_float(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_init(value self, value arg1, value arg2, value arg3, value arg4)
{
CAMLparam5(self, arg1, arg2, arg3, arg4);

graphene_vec4_t* result = graphene_vec4_init(graphene_vec4_t_val(self), Double_val(arg1), Double_val(arg2), Double_val(arg3), Double_val(arg4));
CAMLreturn(graphene_vec4_t_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_init(value self, value arg1, value arg2, value arg3, value arg4)
{
CAMLparam5(self, arg1, arg2, arg3, arg4);
(void)self;
(void)arg1;
(void)arg2;
(void)arg3;
(void)arg4;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_get_z(value self)
{
CAMLparam1(self);

float result = graphene_vec4_get_z(graphene_vec4_t_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_get_z(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_get_y(value self)
{
CAMLparam1(self);

float result = graphene_vec4_get_y(graphene_vec4_t_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_get_y(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_get_xyz(value self)
{
CAMLparam1(self);
graphene_vec3_t out1 = {0};

graphene_vec4_get_xyz(graphene_vec4_t_val(self), &out1);
CAMLreturn(graphene_vec3_t_copy_to_ml(&out1));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_get_xyz(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_get_xy(value self)
{
CAMLparam1(self);
graphene_vec2_t out1 = {0};

graphene_vec4_get_xy(graphene_vec4_t_val(self), &out1);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out1));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_get_xy(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_get_x(value self)
{
CAMLparam1(self);

float result = graphene_vec4_get_x(graphene_vec4_t_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_get_x(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_get_w(value self)
{
CAMLparam1(self);

float result = graphene_vec4_get_w(graphene_vec4_t_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_get_w(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)

CAMLexport CAMLprim value ml_graphene_vec4_equal(value self, value arg1)
{
CAMLparam2(self, arg1);

bool result = graphene_vec4_equal(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1));
CAMLreturn(Val_bool(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_equal(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.2");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_dot(value self, value arg1)
{
CAMLparam2(self, arg1);

float result = graphene_vec4_dot(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_dot(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_divide(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec4_t out2 = {0};

graphene_vec4_divide(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1), &out2);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_divide(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec4_add(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec4_t out2 = {0};

graphene_vec4_add(graphene_vec4_t_val(self), graphene_vec4_t_val(arg1), &out2);
CAMLreturn(graphene_vec4_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec4_add(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec4 requires Graphene >= 1.0");
return Val_unit;
}
#endif

GType graphene_vec4_get_type (void);


CAMLprim value ml_graphene_vec4_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(graphene_vec4_get_type()));
}
