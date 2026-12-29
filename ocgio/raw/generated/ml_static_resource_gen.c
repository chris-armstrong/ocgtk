/* GENERATED CODE - DO NOT EDIT */
/* C bindings for StaticResource */

#include <gio/gio.h>
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/fail.h>
#include <caml/hash.h>
#include <caml/custom.h>
#include "wrappers.h"

#include <gio/gio.h>
/* Include library-specific type conversions and forward declarations */
#include "gio_decls.h"

value GStaticResource_adopt_to_ml(const GStaticResource *ptr) {
  if (ptr == NULL) return Val_none;
  return ml_gir_record_val_ptr_with_type(0, ptr);
}



#if GLIB_CHECK_VERSION(2,32,0)

CAMLexport CAMLprim value ml_g_static_resource_init(value self)
{
CAMLparam1(self);

g_static_resource_init(GStaticResource_val(self));
CAMLreturn(Val_unit);
}

#else

CAMLexport CAMLprim value ml_g_static_resource_init(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("StaticResource requires GLib >= 2.32");
return Val_unit;
}
#endif

#if GLIB_CHECK_VERSION(2,32,0)

CAMLexport CAMLprim value ml_g_static_resource_get_resource(value self)
{
CAMLparam1(self);

GResource* result = g_static_resource_get_resource(GStaticResource_val(self));
CAMLreturn(GResource_copy_to_ml(result));
}

#else

CAMLexport CAMLprim value ml_g_static_resource_get_resource(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("StaticResource requires GLib >= 2.32");
return Val_unit;
}
#endif

#if GLIB_CHECK_VERSION(2,32,0)

CAMLexport CAMLprim value ml_g_static_resource_fini(value self)
{
CAMLparam1(self);

g_static_resource_fini(GStaticResource_val(self));
CAMLreturn(Val_unit);
}

#else

CAMLexport CAMLprim value ml_g_static_resource_fini(value self)
{
CAMLparam1(self);
(void)self;
caml_failwith("StaticResource requires GLib >= 2.32");
return Val_unit;
}
#endif
