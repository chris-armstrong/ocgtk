/* GENERATED CODE - DO NOT EDIT */
/* C bindings for TreeIter */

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

value GtkTreeIter_adopt_to_ml(const GtkTreeIter *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gtk_tree_iter_get_type(), ptr);
}

value GtkTreeIter_copy_to_ml(const GtkTreeIter *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gtk_tree_iter_get_type(), g_boxed_copy(gtk_tree_iter_get_type(), ptr));
}

GtkTreeIter *GtkTreeIter_copy_from_ml(value val) {
  return g_boxed_copy(gtk_tree_iter_get_type(), GtkTreeIter_val(val));
}



GType gtk_tree_iter_get_type (void);


CAMLprim value ml_gtk_tree_iter_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gtk_tree_iter_get_type()));
}

CAMLprim value ml_gtk_tree_iter_field_get_stamp(value self)
{
  CAMLparam1(self);
  CAMLlocal1(result);
  const GtkTreeIter *ptr = GtkTreeIter_val(self);
  result = Val_int(ptr->stamp);
  CAMLreturn(result);
}

CAMLprim value ml_gtk_tree_iter_field_copy(value self)
{
  CAMLparam1(self);
  CAMLreturn(GtkTreeIter_copy_to_ml(GtkTreeIter_val(self)));
}
