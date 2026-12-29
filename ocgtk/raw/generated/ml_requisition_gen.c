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

value GtkRequisition_adopt_to_ml(const GtkRequisition *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gtk_requisition_get_type(), ptr);
}

value GtkRequisition_copy_to_ml(const GtkRequisition *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gtk_requisition_get_type(), g_boxed_copy(gtk_requisition_get_type(), ptr));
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
