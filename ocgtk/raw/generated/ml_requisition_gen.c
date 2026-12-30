/* GENERATED CODE - DO NOT EDIT */
/* C bindings for Requisition */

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

value GtkRequisition_copy_to_ml(const GtkRequisition *ptr) {
  if (ptr == NULL) ml_raise_null_record("Gtk.Requisition");
  CAMLparam0();
  CAMLlocal1(result);
  result = caml_alloc(2, 0);
  Store_field(result, 0, Val_int(ptr->width));
  Store_field(result, 1, Val_int(ptr->height));
  CAMLreturn(result);
}

GtkRequisition *GtkRequisition_from_ml(value val, GtkRequisition *out) {
  *out = (GtkRequisition){0};
  out->width = ml_int_in_range(Field(val, 0), G_MININT, G_MAXINT, "Gtk.Requisition.width");
  out->height = ml_int_in_range(Field(val, 1), G_MININT, G_MAXINT, "Gtk.Requisition.height");
  return out;
}

value GtkRequisition_adopt_to_ml(const GtkRequisition *ptr) {
  value result = GtkRequisition_copy_to_ml(ptr);
  g_boxed_free(gtk_requisition_get_type(), (gpointer)ptr);
  return result;
}

GtkRequisition *GtkRequisition_copy_from_ml(value val) {
  return g_boxed_copy(gtk_requisition_get_type(), GtkRequisition_val(val));
}



CAMLexport CAMLprim value ml_gtk_requisition_new(value unit)
{
CAMLparam1(unit);

GtkRequisition *obj = gtk_requisition_new();

CAMLreturn(GtkRequisition_adopt_to_ml(obj));
}
GType gtk_requisition_get_type (void);


CAMLprim value ml_gtk_requisition_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gtk_requisition_get_type()));
}

CAMLprim value ml_gtk_requisition_of_value(value gvalue)
{
  CAMLparam1(gvalue);
  CAMLreturn(GtkRequisition_copy_to_ml(ml_gvalue_boxed_ptr(gvalue, gtk_requisition_get_type())));
}

CAMLprim value ml_gtk_requisition_to_value(value val)
{
  CAMLparam1(val);
  CAMLreturn(ml_gvalue_of_boxed_ptr(gtk_requisition_get_type(), GtkRequisition_val(val)));
}

CAMLprim value ml_gtk_requisition_set_closure_arg(value argv, value pos, value val)
{
  CAMLparam3(argv, pos, val);
  GtkRequisition *target = ml_closure_boxed_arg(argv, pos, gtk_requisition_get_type());
  *target = *GtkRequisition_val(val);
  CAMLreturn(Val_unit);
}
