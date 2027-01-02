/* GENERATED CODE - DO NOT EDIT */
/* C bindings for ComponentTransfer */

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

#if GTK_CHECK_VERSION(4,20,0)
value GskComponentTransfer_adopt_to_ml(const GskComponentTransfer *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gsk_component_transfer_get_type(), ptr);
}

value GskComponentTransfer_copy_to_ml(const GskComponentTransfer *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gsk_component_transfer_get_type(), g_boxed_copy(gsk_component_transfer_get_type(), ptr));
}

GskComponentTransfer *GskComponentTransfer_copy_from_ml(value val) {
  return g_boxed_copy(gsk_component_transfer_get_type(), GskComponentTransfer_val(val));
}

#endif

#if GTK_CHECK_VERSION(4,20,0)


CAMLexport CAMLprim value ml_gsk_component_transfer_new_discrete(value arg1)
{
CAMLparam1(arg1);
    int arg1_length = Wosize_val(arg1);
    float* c_arg1 = (float*)g_malloc(sizeof(float) * arg1_length);
    for (int i = 0; i < arg1_length; i++) {
      c_arg1[i] = Double_array_field(arg1, i);
    }

GskComponentTransfer *obj = gsk_component_transfer_new_discrete(arg1_length, c_arg1);

    g_free(c_arg1);
CAMLreturn(ml_check_constructed(GskComponentTransfer_adopt_to_ml(obj), "gsk_component_transfer_new_discrete"));
}
CAMLexport CAMLprim value ml_gsk_component_transfer_new_gamma(value arg1, value arg2, value arg3)
{
CAMLparam3(arg1, arg2, arg3);

GskComponentTransfer *obj = gsk_component_transfer_new_gamma(Double_val(arg1), Double_val(arg2), Double_val(arg3));

CAMLreturn(ml_check_constructed(GskComponentTransfer_adopt_to_ml(obj), "gsk_component_transfer_new_gamma"));
}
CAMLexport CAMLprim value ml_gsk_component_transfer_new_identity(value unit)
{
CAMLparam1(unit);

GskComponentTransfer *obj = gsk_component_transfer_new_identity();

CAMLreturn(ml_check_constructed(GskComponentTransfer_adopt_to_ml(obj), "gsk_component_transfer_new_identity"));
}
CAMLexport CAMLprim value ml_gsk_component_transfer_new_levels(value arg1)
{
CAMLparam1(arg1);

GskComponentTransfer *obj = gsk_component_transfer_new_levels(Double_val(arg1));

CAMLreturn(ml_check_constructed(GskComponentTransfer_adopt_to_ml(obj), "gsk_component_transfer_new_levels"));
}
CAMLexport CAMLprim value ml_gsk_component_transfer_new_linear(value arg1, value arg2)
{
CAMLparam2(arg1, arg2);

GskComponentTransfer *obj = gsk_component_transfer_new_linear(Double_val(arg1), Double_val(arg2));

CAMLreturn(ml_check_constructed(GskComponentTransfer_adopt_to_ml(obj), "gsk_component_transfer_new_linear"));
}
CAMLexport CAMLprim value ml_gsk_component_transfer_new_table(value arg1)
{
CAMLparam1(arg1);
    int arg1_length = Wosize_val(arg1);
    float* c_arg1 = (float*)g_malloc(sizeof(float) * arg1_length);
    for (int i = 0; i < arg1_length; i++) {
      c_arg1[i] = Double_array_field(arg1, i);
    }

GskComponentTransfer *obj = gsk_component_transfer_new_table(arg1_length, c_arg1);

    g_free(c_arg1);
CAMLreturn(ml_check_constructed(GskComponentTransfer_adopt_to_ml(obj), "gsk_component_transfer_new_table"));
}
GType gsk_component_transfer_get_type (void);


CAMLprim value ml_gsk_component_transfer_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gsk_component_transfer_get_type()));
}

#else


CAMLexport CAMLprim value ml_gsk_component_transfer_new_discrete(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("ComponentTransfer requires GTK >= 4.20");
return Val_unit;
}


CAMLexport CAMLprim value ml_gsk_component_transfer_new_gamma(value arg1, value arg2, value arg3)
{
CAMLparam3(arg1, arg2, arg3);
(void)arg1;
(void)arg2;
(void)arg3;
caml_failwith("ComponentTransfer requires GTK >= 4.20");
return Val_unit;
}


CAMLexport CAMLprim value ml_gsk_component_transfer_new_identity(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("ComponentTransfer requires GTK >= 4.20");
return Val_unit;
}


CAMLexport CAMLprim value ml_gsk_component_transfer_new_levels(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("ComponentTransfer requires GTK >= 4.20");
return Val_unit;
}


CAMLexport CAMLprim value ml_gsk_component_transfer_new_linear(value arg1, value arg2)
{
CAMLparam2(arg1, arg2);
(void)arg1;
(void)arg2;
caml_failwith("ComponentTransfer requires GTK >= 4.20");
return Val_unit;
}


CAMLexport CAMLprim value ml_gsk_component_transfer_new_table(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("ComponentTransfer requires GTK >= 4.20");
return Val_unit;
}


CAMLexport CAMLprim value ml_gsk_component_transfer_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("ComponentTransfer requires GTK >= 4.20");
return Val_unit;
}

#endif
