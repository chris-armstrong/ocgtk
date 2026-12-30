/* GENERATED CODE - DO NOT EDIT */
/* C bindings for TimeCoord */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gdk/gdk.h>
/* Include library-specific type conversions and forward declarations */
#include "gdk_decls.h"

value GdkTimeCoord_copy_to_ml(const GdkTimeCoord *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gdk.TimeCoord");
  CAMLparam0();
  CAMLlocal2(result, item);
  result = caml_alloc(3, 0);
  Store_field(result, 0, Val_uint32(ptr->time));
  Store_field(result, 1, Val_GdkAxisFlags(ptr->flags));
  item = caml_alloc_float_array(12);
  for (int i = 0; i < 12; i++) Store_double_array_field(item, i, ptr->axes[i]);
  Store_field(result, 2, item);
  CAMLreturn(result);
}

GdkTimeCoord *GdkTimeCoord_from_ml(value val, GdkTimeCoord *out) {
  *out = (GdkTimeCoord){0};
  out->time = UInt32_val(Field(val, 0));
  out->flags = GdkAxisFlags_val(Field(val, 1));
  ml_check_array_length(Field(val, 2), 12, "Gdk.TimeCoord.axes");
  for (int i = 0; i < 12; i++) out->axes[i] = Double_array_field(Field(val, 2), i);
  return out;
}

value GdkTimeCoord_adopt_to_ml(const GdkTimeCoord *ptr) {
  value result = GdkTimeCoord_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GdkTimeCoord *GdkTimeCoord_copy_from_ml(value val) {
  return ml_gir_record_dup(GdkTimeCoord_val(val), sizeof(GdkTimeCoord));
}


