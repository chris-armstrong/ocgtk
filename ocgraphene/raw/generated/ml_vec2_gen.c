/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Vec2 */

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

value graphene_vec2_t_adopt_to_ml(const graphene_vec2_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(graphene_vec2_get_type(), ptr);
}

value graphene_vec2_t_copy_to_ml(const graphene_vec2_t *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(graphene_vec2_get_type(), g_boxed_copy(graphene_vec2_get_type(), ptr));
}

graphene_vec2_t *graphene_vec2_t_copy_from_ml(value val) {
  return g_boxed_copy(graphene_vec2_get_type(), graphene_vec2_t_val(val));
}



#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_alloc(value unit)
{
CAMLparam1(unit);

graphene_vec2_t *obj = graphene_vec2_alloc();

CAMLreturn(graphene_vec2_t_adopt_to_ml(obj));
}
#else

CAMLexport CAMLprim value ml_graphene_vec2_alloc(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_to_float(value self)
{
CAMLparam1(self);
float out1[2];

graphene_vec2_to_float(graphene_vec2_t_val(self), out1);
    int out1_length = 2;
    CAMLlocal1(ml_out1);
    ml_out1 = caml_alloc(out1_length, 0);
    for (int i = 0; i < out1_length; i++) {
      Store_field(ml_out1, i, caml_copy_double(out1[i]));
    }

CAMLreturn(ml_out1);
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_to_float(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_subtract(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec2_t out2 = {0};

graphene_vec2_subtract(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1), &out2);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_subtract(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)

CAMLexport CAMLprim value ml_graphene_vec2_scale(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec2_t out2 = {0};

graphene_vec2_scale(graphene_vec2_t_val(self), Double_val(arg1), &out2);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_scale(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.2");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_normalize(value self)
{
CAMLparam1(self);
graphene_vec2_t out1 = {0};

graphene_vec2_normalize(graphene_vec2_t_val(self), &out1);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out1));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_normalize(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)

CAMLexport CAMLprim value ml_graphene_vec2_negate(value self)
{
CAMLparam1(self);
graphene_vec2_t out1 = {0};

graphene_vec2_negate(graphene_vec2_t_val(self), &out1);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out1));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_negate(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec2 requires Graphene >= 1.2");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)

CAMLexport CAMLprim value ml_graphene_vec2_near(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

bool result = graphene_vec2_near(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1), Double_val(arg2));
CAMLreturn(Val_bool(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_near(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Vec2 requires Graphene >= 1.2");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_multiply(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec2_t out2 = {0};

graphene_vec2_multiply(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1), &out2);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_multiply(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_min(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec2_t out2 = {0};

graphene_vec2_min(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1), &out2);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_min(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_max(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec2_t out2 = {0};

graphene_vec2_max(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1), &out2);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_max(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_length(value self)
{
CAMLparam1(self);

float result = graphene_vec2_length(graphene_vec2_t_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_length(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,10,0)

CAMLexport CAMLprim value ml_graphene_vec2_interpolate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
graphene_vec2_t out3 = {0};

graphene_vec2_interpolate(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1), Double_val(arg2), &out3);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out3));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_interpolate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Vec2 requires Graphene >= 1.10");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_init_from_vec2(value self, value arg1)
{
CAMLparam2(self, arg1);

graphene_vec2_t* result = graphene_vec2_init_from_vec2(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1));
CAMLreturn(graphene_vec2_t_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_init_from_vec2(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_init_from_float(value self, value arg1)
{
CAMLparam2(self, arg1);
    int arg1_length = Wosize_val(arg1);
    float* c_arg1 = (float*)g_malloc(sizeof(float) * arg1_length);
    for (int i = 0; i < arg1_length; i++) {
      c_arg1[i] = Double_val(Field(arg1, i));
    }

graphene_vec2_t* result = graphene_vec2_init_from_float(graphene_vec2_t_val(self), c_arg1);
    g_free(c_arg1);
CAMLreturn(graphene_vec2_t_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_init_from_float(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_init(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

graphene_vec2_t* result = graphene_vec2_init(graphene_vec2_t_val(self), Double_val(arg1), Double_val(arg2));
CAMLreturn(graphene_vec2_t_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_init(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_get_y(value self)
{
CAMLparam1(self);

float result = graphene_vec2_get_y(graphene_vec2_t_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_get_y(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_get_x(value self)
{
CAMLparam1(self);

float result = graphene_vec2_get_x(graphene_vec2_t_val(self));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_get_x(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)

CAMLexport CAMLprim value ml_graphene_vec2_equal(value self, value arg1)
{
CAMLparam2(self, arg1);

bool result = graphene_vec2_equal(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1));
CAMLreturn(Val_bool(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_equal(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.2");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_dot(value self, value arg1)
{
CAMLparam2(self, arg1);

float result = graphene_vec2_dot(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1));
CAMLreturn(caml_copy_double(result));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_dot(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_divide(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec2_t out2 = {0};

graphene_vec2_divide(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1), &out2);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_divide(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)

CAMLexport CAMLprim value ml_graphene_vec2_add(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_vec2_t out2 = {0};

graphene_vec2_add(graphene_vec2_t_val(self), graphene_vec2_t_val(arg1), &out2);
CAMLreturn(graphene_vec2_t_copy_to_ml(&out2));
}

#else

CAMLexport CAMLprim value ml_graphene_vec2_add(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Vec2 requires Graphene >= 1.0");
return Val_unit;
}
#endif

GType graphene_vec2_get_type (void);


CAMLprim value ml_graphene_vec2_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(graphene_vec2_get_type()));
}
