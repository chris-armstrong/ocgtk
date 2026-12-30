/* GENERATED CODE - DO NOT EDIT */
/* C bindings for KeymapKey */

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

value GdkKeymapKey_copy_to_ml(const GdkKeymapKey *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gdk.KeymapKey");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(3, 0);
  Store_field(result, 0, Val_int(ptr->keycode));
  Store_field(result, 1, Val_int(ptr->group));
  Store_field(result, 2, Val_int(ptr->level));
  CAMLreturn(result);
}

GdkKeymapKey *GdkKeymapKey_from_ml(value val, GdkKeymapKey *out) {
  *out = (GdkKeymapKey){0};
  out->keycode = ml_int_in_range(Field(val, 0), 0, G_MAXUINT, "Gdk.KeymapKey.keycode");
  out->group = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "Gdk.KeymapKey.group");
  out->level = ml_int_in_range(Field(val, 2), G_MININT, G_MAXINT, "Gdk.KeymapKey.level");
  return out;
}

value GdkKeymapKey_adopt_to_ml(const GdkKeymapKey *ptr) {
  value result = GdkKeymapKey_copy_to_ml(ptr);
  g_free((gpointer)ptr);
  return result;
}

GdkKeymapKey *GdkKeymapKey_copy_from_ml(value val) {
  return ml_gir_record_dup(GdkKeymapKey_val(val), sizeof(GdkKeymapKey));
}


