/* GENERATED CODE - DO NOT EDIT */
/* Forward declarations for generated enum, bitfield, class and record converters */

#ifndef _pangocairo_decls_h_
#define _pangocairo_decls_h_

#include <pango/pangocairo.h>
#include <caml/mlvalues.h>

/* Dependency headers for cross-namespace types */
#include "gio_decls.h"
#include "pango_decls.h"
#include "cairo_decls.h"

/* Class-specific conversion macros (shared) */
/* Interface-specific conversion macros (shared) */
#if PANGO_VERSION_CHECK(1,18,0)
#ifndef Val_PangoCairoFont
#define PangoCairoFont_val(val) ((PangoCairoFont*)ml_gobject_ext_of_val(val))
#define Val_PangoCairoFont(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoCairoFont */

#endif
#if PANGO_VERSION_CHECK(1,10,0)
#ifndef Val_PangoCairoFontMap
#define PangoCairoFontMap_val(val) ((PangoCairoFontMap*)ml_gobject_ext_of_val(val))
#define Val_PangoCairoFontMap(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoCairoFontMap */

#endif
/* Record converters. X_copy_to_ml copies a record C keeps, X_adopt_to_ml
   takes over one the caller owns, and X_static_to_ml wraps one that C owns
   for the life of the program. X_val lends a record to C, and
   X_copy_from_ml gives C a copy to keep. */
/* Const-safe string extraction for setters */
#define ML_DECL_CONST_STRING(name, expr) const gchar *name = (const gchar *)(expr)

/* Note: Res_Ok, Res_Error, ValUnit, and Val_GError are defined in wrappers.h */


#include "pangocairo_core.h"

#endif /* _pangocairo_decls_h_ */
