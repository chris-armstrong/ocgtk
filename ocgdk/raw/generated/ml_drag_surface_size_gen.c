/* GENERATED CODE - DO NOT EDIT */
/* C bindings for DragSurfaceSize */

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

#if GTK_CHECK_VERSION(4,12,0)
value GdkDragSurfaceSize_adopt_to_ml(const GdkDragSurfaceSize *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gdk_drag_surface_size_get_type(), ptr);
}

value GdkDragSurfaceSize_copy_to_ml(const GdkDragSurfaceSize *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(gdk_drag_surface_size_get_type(), g_boxed_copy(gdk_drag_surface_size_get_type(), ptr));
}

GdkDragSurfaceSize *GdkDragSurfaceSize_copy_from_ml(value val) {
  return g_boxed_copy(gdk_drag_surface_size_get_type(), GdkDragSurfaceSize_val(val));
}

#endif

#if GTK_CHECK_VERSION(4,12,0)


CAMLexport CAMLprim value ml_gdk_drag_surface_size_set_size(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);

gdk_drag_surface_size_set_size(GdkDragSurfaceSize_val(self), Int_val(arg1), Int_val(arg2));
CAMLreturn(Val_unit);
}

GType gdk_drag_surface_size_get_type (void);


CAMLprim value ml_gdk_drag_surface_size_get_type(value unit)
{
  CAMLparam1(unit);
  CAMLreturn(Val_long(gdk_drag_surface_size_get_type()));
}

#else


CAMLexport CAMLprim value ml_gdk_drag_surface_size_set_size(value self, value arg1, value arg2)
{
CAMLparam3(self, arg1, arg2);
(void)self;
(void)arg1;
(void)arg2;
caml_failwith("DragSurfaceSize requires GTK >= 4.12");
return Val_unit;
}


CAMLexport CAMLprim value ml_gdk_drag_surface_size_get_type(value unit)
{
CAMLparam1(unit);
(void)unit;
caml_failwith("DragSurfaceSize requires GTK >= 4.12");
return Val_unit;
}

#endif
