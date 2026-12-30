/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Border */

#include <gtk/gtk.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"
#include "converters.h"

#include <gtk/gtk.h>
/* Include library-specific type conversions and forward declarations */
#include "gtk_decls.h"

value GtkBorder_copy_to_ml(const GtkBorder *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gtk.Border");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(4, 0);
  Store_field(result, 0, Val_int16(ptr->left));
  Store_field(result, 1, Val_int16(ptr->right));
  Store_field(result, 2, Val_int16(ptr->top));
  Store_field(result, 3, Val_int16(ptr->bottom));
  CAMLreturn(result);
}

GtkBorder *GtkBorder_from_ml(value val, GtkBorder *out) {
  *out = (GtkBorder){0};
  out->left = Int16_val(Field(val, 0));
  out->right = Int16_val(Field(val, 1));
  out->top = Int16_val(Field(val, 2));
  out->bottom = Int16_val(Field(val, 3));
  return out;
}

value GtkBorder_adopt_to_ml(const GtkBorder *ptr) {
  value result = GtkBorder_copy_to_ml(ptr);
  g_boxed_free(gtk_border_get_type(), (gpointer)ptr);
  return result;
}

GtkBorder *GtkBorder_copy_from_ml(value val) {
  return g_boxed_copy(gtk_border_get_type(), GtkBorder_val(val));
}



CAMLexport CAMLprim value ml_gtk_border_new(value unit)
{
CAMLparam1(unit);

GtkBorder *obj = gtk_border_new();

CAMLreturn(GtkBorder_adopt_to_ml(obj));
}
GType gtk_border_get_type (void);


CAMLprim value ml_gtk_border_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gtk_border_get_type()));
}

CAMLprim value ml_gtk_border_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(GtkBorder_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, gtk_border_get_type())));
}

CAMLprim value ml_gtk_border_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(gtk_border_get_type(), GtkBorder_val(val)));
}

CAMLprim value ml_gtk_border_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  GtkBorder *target = ml_closure_boxed_arg(argv, pos, gtk_border_get_type());
  *target = *GtkBorder_val(val);
  CAMLreturn(Val_unit);
}
