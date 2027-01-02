/* GENERATED CODE - DO NOT EDIT */
/* C bindings for AccessibleList */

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

#if GTK_CHECK_VERSION(4,14,0)
value GtkAccessibleList_adopt_to_ml(const GtkAccessibleList *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gtk_accessible_list_get_type(), ptr);
}

value GtkAccessibleList_copy_to_ml(const GtkAccessibleList *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gtk_accessible_list_get_type(), g_boxed_copy(gtk_accessible_list_get_type(), ptr));
}

GtkAccessibleList *GtkAccessibleList_copy_from_ml(value val) {
  return g_boxed_copy(gtk_accessible_list_get_type(), GtkAccessibleList_val(val));
}

#endif

#if GTK_CHECK_VERSION(4,14,0)


CAMLexport CAMLprim value ml_gtk_accessible_list_new_from_list(value arg1)
{
CAMLparam1(arg1);
    GList* arg1_list = NULL;
    GList_val_with(arg1, arg1_list, (gpointer)GtkAccessible_val(Field(_iter, 0)));

GtkAccessibleList *obj = gtk_accessible_list_new_from_list(arg1_list);

    g_list_free(arg1_list);
CAMLreturn(ml_check_constructed(GtkAccessibleList_adopt_to_ml(obj), "gtk_accessible_list_new_from_list"));
}
CAMLexport CAMLprim value ml_gtk_accessible_list_get_objects(value self)
{
CAMLparam1(self);

CAMLlocal3(result, item, cell);
    GList* c_result = gtk_accessible_list_get_objects(GtkAccessibleList_val(self));
Val_GList_with(c_result, result, item, cell, Val_GtkAccessible(ml_object_ref((gpointer)_tmp->data)));
    g_list_free(c_result);
    CAMLreturn(result);
}

GType gtk_accessible_list_get_type (void);


CAMLprim value ml_gtk_accessible_list_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gtk_accessible_list_get_type()));
}

#else


CAMLexport CAMLprim value ml_gtk_accessible_list_new_from_list(value arg1)
{
CAMLparam1(arg1);
(void)arg1;
caml_failwith("AccessibleList requires GTK >= 4.14");
return Val_unit;
}


CAMLexport CAMLprim value ml_gtk_accessible_list_get_objects(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("AccessibleList requires GTK >= 4.14");
return Val_unit;
}


CAMLexport CAMLprim value ml_gtk_accessible_list_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("AccessibleList requires GTK >= 4.14");
return Val_unit;
}

#endif
