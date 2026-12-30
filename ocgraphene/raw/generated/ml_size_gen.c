/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Size */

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
value graphene_size_t_copy_to_ml(const graphene_size_t *ptr) {
  if (ptr == NULL) ml_raise_null_record("Graphene.Size");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2 * Double_wosize, Double_array_tag);
  Store_double_flat_field(result, 0, ptr->width);
  Store_double_flat_field(result, 1, ptr->height);
  CAMLreturn(result);
}

graphene_size_t *graphene_size_t_from_ml(value val, graphene_size_t *out) {
  *out = (graphene_size_t){0};
  out->width = Double_flat_field(val, 0);
  out->height = Double_flat_field(val, 1);
  return out;
}

value graphene_size_t_adopt_to_ml(const graphene_size_t *ptr) {
  value result = graphene_size_t_copy_to_ml(ptr);
  g_boxed_free(graphene_size_get_type(), (gpointer)ptr);
  return result;
}

graphene_size_t *graphene_size_t_copy_from_ml(value val) {
  return g_boxed_copy(graphene_size_get_type(), graphene_size_t_val(val));
}

#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)


CAMLexport CAMLprim value ml_graphene_size_scale(value self, value arg1)
{
CAMLparam2(self, arg1);
graphene_size_t out2 = {0};

graphene_size_scale(graphene_size_t_val(self), Double_val(arg1), &out2);
CAMLreturn(graphene_size_t_copy_to_ml(&out2));
}

CAMLexport CAMLprim value ml_graphene_size_interpolate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
graphene_size_t out3 = {0};

graphene_size_interpolate(graphene_size_t_val(self), graphene_size_t_val(arg1), Double_val(arg2), &out3);
CAMLreturn(graphene_size_t_copy_to_ml(&out3));
}

CAMLexport CAMLprim value ml_graphene_size_init_from_size(value arg1)
{
CAMLparam1(arg1);
graphene_size_t *instance = &(graphene_size_t){0};

graphene_size_init_from_size(instance, graphene_size_t_val(arg1));
CAMLreturn(graphene_size_t_copy_to_ml(instance));
}

CAMLexport CAMLprim value ml_graphene_size_init(value arg1, value arg2)
{
CAMLparam2(arg1, arg2);
graphene_size_t *instance = &(graphene_size_t){0};

graphene_size_init(instance, Double_val(arg1), Double_val(arg2));
CAMLreturn(graphene_size_t_copy_to_ml(instance));
}

CAMLexport CAMLprim value ml_graphene_size_equal(value self, value arg1)
{
CAMLparam2(self, arg1);

bool result = graphene_size_equal(graphene_size_t_val(self), graphene_size_t_val(arg1));
CAMLreturn(Val_bool(result));
}

GType graphene_size_get_type (void);


CAMLprim value ml_graphene_size_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(graphene_size_get_type()));
}

CAMLprim value ml_graphene_size_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(graphene_size_t_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, graphene_size_get_type())));
}

CAMLprim value ml_graphene_size_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(graphene_size_get_type(), graphene_size_t_val(val)));
}

CAMLprim value ml_graphene_size_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  graphene_size_t *target = ml_closure_boxed_arg(argv, pos, graphene_size_get_type());
  *target = *graphene_size_t_val(val);
  CAMLreturn(Val_unit);
}

#else


CAMLexport CAMLprim value ml_graphene_size_equal(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_size_init(value arg1, value arg2)
{
CAMLparam2(arg1, arg2);
(void)arg1;
(void)arg2;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_size_init_from_size(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_size_interpolate(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_size_scale(value self, value arg1)
{
CAMLparam2(self, arg1);
(void)self;
(void)arg1;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}


CAMLexport CAMLprim value ml_graphene_size_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}

CAMLexport CAMLprim value ml_graphene_size_of_value(value gvalue)
{
CAMLparam1(gvalue);
(void)gvalue;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}

CAMLexport CAMLprim value ml_graphene_size_to_value(value val)
{
CAMLparam1(val);
(void)val;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}

CAMLexport CAMLprim value ml_graphene_size_set_closure_arg(value argv, value pos, value val)
{
CAMLparam3(argv, pos, val);
(void)argv;
(void)pos;
(void)val;
caml_failwith("Size requires Graphene >= 1.0");
return Val_unit;
}

#endif
