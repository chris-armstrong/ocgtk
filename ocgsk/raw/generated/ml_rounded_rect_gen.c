/* GENERATED CODE - DO NOT EDIT */
/* C bindings for RoundedRect */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gsk/gsk.h>
/* Include library-specific type conversions and forward declarations */
#include "gsk_decls.h"

value GskRoundedRect_copy_to_ml(const GskRoundedRect *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gsk.RoundedRect");
  CAMLparam0();
  CAMLlocal2(result, item);
  result = caml_alloc(2, 0);
  Store_field(result, 0, graphene_rect_t_copy_to_ml(&ptr->bounds));
  item = caml_alloc(4, 0);
  for (int i = 0; i < 4; i++) Store_field(item, i, graphene_size_t_copy_to_ml(&ptr->corner[i]));
  Store_field(result, 1, item);
  CAMLreturn(result);
}

GskRoundedRect *GskRoundedRect_from_ml(value val, GskRoundedRect *out) {
  *out = (GskRoundedRect){0};
  out->bounds = *graphene_rect_t_val(Field(val, 0));
  ml_check_array_length(Field(val, 1), 4, "Gsk.RoundedRect.corner");
  for (int i = 0; i < 4; i++) out->corner[i] = *graphene_size_t_val(Field(Field(val, 1), i));
  return out;
}

value GskRoundedRect_adopt_to_ml(const GskRoundedRect *ptr) {
  value result = GskRoundedRect_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GskRoundedRect *GskRoundedRect_copy_from_ml(value val) {
  return ml_gir_record_dup(GskRoundedRect_val(val), sizeof(GskRoundedRect));
}



CAMLexport CAMLprim value ml_gsk_rounded_rect_shrink(value self, value arg1, value arg2, value arg3, value arg4)
{
CAMLparam5(self, arg1, arg2, arg3, arg4);

GskRoundedRect* result = gsk_rounded_rect_shrink(GskRoundedRect_val(self), Double_val(arg1), Double_val(arg2), Double_val(arg3), Double_val(arg4));
CAMLreturn(GskRoundedRect_copy_to_ml(result));
}

CAMLexport CAMLprim value ml_gsk_rounded_rect_offset(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

GskRoundedRect* result = gsk_rounded_rect_offset(GskRoundedRect_val(self), Double_val(arg1), Double_val(arg2));
CAMLreturn(GskRoundedRect_copy_to_ml(result));
}

CAMLexport CAMLprim value ml_gsk_rounded_rect_normalize(value self)
{
CAMLparam1(self);

GskRoundedRect* result = gsk_rounded_rect_normalize(GskRoundedRect_val(self));
CAMLreturn(GskRoundedRect_copy_to_ml(result));
}

CAMLexport CAMLprim value ml_gsk_rounded_rect_is_rectilinear(value self)
{
CAMLparam1(self);

gboolean result = gsk_rounded_rect_is_rectilinear(GskRoundedRect_val(self));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_gsk_rounded_rect_intersects_rect(value self, value arg1)
{
CAMLparam2(self, arg1);

gboolean result = gsk_rounded_rect_intersects_rect(GskRoundedRect_val(self), graphene_rect_t_val(arg1));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_gsk_rounded_rect_init_from_rect(value arg1, value arg2)
{
CAMLparam2(arg1, arg2);
GskRoundedRect *instance = &(GskRoundedRect){0};

gsk_rounded_rect_init_from_rect(instance, graphene_rect_t_val(arg1), Double_val(arg2));
CAMLreturn(GskRoundedRect_copy_to_ml(instance));
}

CAMLexport CAMLprim value ml_gsk_rounded_rect_init(value arg1, value arg2, value arg3, value arg4, value arg5)
{
CAMLparam5(arg1, arg2, arg3, arg4, arg5);
GskRoundedRect *instance = &(GskRoundedRect){0};

gsk_rounded_rect_init(instance, graphene_rect_t_val(arg1), graphene_size_t_val(arg2), graphene_size_t_val(arg3), graphene_size_t_val(arg4), graphene_size_t_val(arg5));
CAMLreturn(GskRoundedRect_copy_to_ml(instance));
}

CAMLexport CAMLprim value ml_gsk_rounded_rect_contains_rect(value self, value arg1)
{
CAMLparam2(self, arg1);

gboolean result = gsk_rounded_rect_contains_rect(GskRoundedRect_val(self), graphene_rect_t_val(arg1));
CAMLreturn(Val_bool(result));
}

CAMLexport CAMLprim value ml_gsk_rounded_rect_contains_point(value self, value arg1)
{
CAMLparam2(self, arg1);

gboolean result = gsk_rounded_rect_contains_point(GskRoundedRect_val(self), graphene_point_t_val(arg1));
CAMLreturn(Val_bool(result));
}
