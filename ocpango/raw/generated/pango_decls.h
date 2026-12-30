/* GENERATED CODE - DO NOT EDIT */
/* Forward declarations for generated enum, bitfield, class and record converters */

#ifndef _pango_decls_h_
#define _pango_decls_h_

#include <pango/pango.h>
#include <caml/mlvalues.h>

/* Dependency headers for cross-namespace types */
#include "gio_decls.h"
#include "cairo_decls.h"

/* Class-specific conversion macros (shared) */
#ifndef Val_PangoContext
#define PangoContext_val(val) ((PangoContext*)ml_gobject_ext_of_val(val))
#define Val_PangoContext(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoContext */

#ifndef Val_PangoCoverage
#define PangoCoverage_val(val) ((PangoCoverage*)ml_gobject_ext_of_val(val))
#define Val_PangoCoverage(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoCoverage */

#ifndef Val_PangoFont
#define PangoFont_val(val) ((PangoFont*)ml_gobject_ext_of_val(val))
#define Val_PangoFont(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoFont */

#ifndef Val_PangoFontFace
#define PangoFontFace_val(val) ((PangoFontFace*)ml_gobject_ext_of_val(val))
#define Val_PangoFontFace(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoFontFace */

#ifndef Val_PangoFontFamily
#define PangoFontFamily_val(val) ((PangoFontFamily*)ml_gobject_ext_of_val(val))
#define Val_PangoFontFamily(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoFontFamily */

#ifndef Val_PangoFontMap
#define PangoFontMap_val(val) ((PangoFontMap*)ml_gobject_ext_of_val(val))
#define Val_PangoFontMap(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoFontMap */

#ifndef Val_PangoFontset
#define PangoFontset_val(val) ((PangoFontset*)ml_gobject_ext_of_val(val))
#define Val_PangoFontset(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoFontset */

#ifndef Val_PangoFontsetSimple
#define PangoFontsetSimple_val(val) ((PangoFontsetSimple*)ml_gobject_ext_of_val(val))
#define Val_PangoFontsetSimple(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoFontsetSimple */

#ifndef Val_PangoLayout
#define PangoLayout_val(val) ((PangoLayout*)ml_gobject_ext_of_val(val))
#define Val_PangoLayout(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoLayout */

#if PANGO_VERSION_CHECK(1,8,0)
#ifndef Val_PangoRenderer
#define PangoRenderer_val(val) ((PangoRenderer*)ml_gobject_ext_of_val(val))
#define Val_PangoRenderer(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_PangoRenderer */

#endif
/* Interface-specific conversion macros (shared) */
/* Record converters. X_copy_to_ml copies a record C keeps, X_adopt_to_ml
   takes over one the caller owns, and X_static_to_ml wraps one that C owns
   for the life of the program. X_val lends a record to C, and
   X_copy_from_ml gives C a copy to keep. */
PangoAnalysis *PangoAnalysis_from_ml(value val, PangoAnalysis *out);
void PangoAnalysis_clear(PangoAnalysis *ptr);
value PangoAnalysis_copy_to_ml(const PangoAnalysis *ptr);

#define PangoAttrClass_val(val) ((PangoAttrClass*)ml_gir_record_ptr_val((val), "PangoAttrClass"))
value PangoAttrClass_adopt_to_ml(const PangoAttrClass *ptr);

PangoAttrColor *PangoAttrColor_from_ml(value val, PangoAttrColor *out);
#define PangoAttrColor_val(val) PangoAttrColor_from_ml((val), &(PangoAttrColor){0})
value PangoAttrColor_adopt_to_ml(const PangoAttrColor *ptr);
value PangoAttrColor_copy_to_ml(const PangoAttrColor *ptr);
PangoAttrColor *PangoAttrColor_copy_from_ml(value val);

PangoAttrFloat *PangoAttrFloat_from_ml(value val, PangoAttrFloat *out);
#define PangoAttrFloat_val(val) PangoAttrFloat_from_ml((val), &(PangoAttrFloat){0})
value PangoAttrFloat_adopt_to_ml(const PangoAttrFloat *ptr);
value PangoAttrFloat_copy_to_ml(const PangoAttrFloat *ptr);
PangoAttrFloat *PangoAttrFloat_copy_from_ml(value val);

PangoAttrFontDesc *PangoAttrFontDesc_from_ml(value val, PangoAttrFontDesc *out);
void PangoAttrFontDesc_clear(PangoAttrFontDesc *ptr);
value PangoAttrFontDesc_copy_to_ml(const PangoAttrFontDesc *ptr);

#if PANGO_VERSION_CHECK(1,38,0)
PangoAttrFontFeatures *PangoAttrFontFeatures_from_ml(value val, PangoAttrFontFeatures *out);
void PangoAttrFontFeatures_clear(PangoAttrFontFeatures *ptr);
value PangoAttrFontFeatures_copy_to_ml(const PangoAttrFontFeatures *ptr);
#endif

PangoAttrInt *PangoAttrInt_from_ml(value val, PangoAttrInt *out);
#define PangoAttrInt_val(val) PangoAttrInt_from_ml((val), &(PangoAttrInt){0})
value PangoAttrInt_adopt_to_ml(const PangoAttrInt *ptr);
value PangoAttrInt_copy_to_ml(const PangoAttrInt *ptr);
PangoAttrInt *PangoAttrInt_copy_from_ml(value val);

#define PangoAttrIterator_val(val) ((PangoAttrIterator*)ml_gir_record_ptr_val((val), "PangoAttrIterator"))
value PangoAttrIterator_adopt_to_ml(const PangoAttrIterator *ptr);
value PangoAttrIterator_copy_to_ml(const PangoAttrIterator *ptr);
PangoAttrIterator *PangoAttrIterator_copy_from_ml(value val);

PangoAttrLanguage *PangoAttrLanguage_from_ml(value val, PangoAttrLanguage *out);
void PangoAttrLanguage_clear(PangoAttrLanguage *ptr);
value PangoAttrLanguage_copy_to_ml(const PangoAttrLanguage *ptr);

#define PangoAttrList_val(val) ((PangoAttrList*)ml_gir_record_ptr_val((val), "PangoAttrList"))
value PangoAttrList_adopt_to_ml(const PangoAttrList *ptr);
value PangoAttrList_copy_to_ml(const PangoAttrList *ptr);
PangoAttrList *PangoAttrList_copy_from_ml(value val);

PangoAttrShape *PangoAttrShape_from_ml(value val, PangoAttrShape *out);
#define PangoAttrShape_val(val) PangoAttrShape_from_ml((val), &(PangoAttrShape){0})
value PangoAttrShape_adopt_to_ml(const PangoAttrShape *ptr);
value PangoAttrShape_copy_to_ml(const PangoAttrShape *ptr);
PangoAttrShape *PangoAttrShape_copy_from_ml(value val);

PangoAttrSize *PangoAttrSize_from_ml(value val, PangoAttrSize *out);
#define PangoAttrSize_val(val) PangoAttrSize_from_ml((val), &(PangoAttrSize){0})
value PangoAttrSize_adopt_to_ml(const PangoAttrSize *ptr);
value PangoAttrSize_copy_to_ml(const PangoAttrSize *ptr);
PangoAttrSize *PangoAttrSize_copy_from_ml(value val);

PangoAttrString *PangoAttrString_from_ml(value val, PangoAttrString *out);
void PangoAttrString_clear(PangoAttrString *ptr);
value PangoAttrString_copy_to_ml(const PangoAttrString *ptr);

#define PangoAttribute_val(val) ((PangoAttribute*)ml_gir_record_ptr_val((val), "PangoAttribute"))
value PangoAttribute_adopt_to_ml(const PangoAttribute *ptr);
value PangoAttribute_copy_to_ml(const PangoAttribute *ptr);
PangoAttribute *PangoAttribute_copy_from_ml(value val);

PangoColor *PangoColor_from_ml(value val, PangoColor *out);
#define PangoColor_val(val) PangoColor_from_ml((val), &(PangoColor){0})
value PangoColor_adopt_to_ml(const PangoColor *ptr);
value PangoColor_copy_to_ml(const PangoColor *ptr);
PangoColor *PangoColor_copy_from_ml(value val);

#define PangoFontDescription_val(val) ((PangoFontDescription*)ml_gir_record_ptr_val((val), "PangoFontDescription"))
value PangoFontDescription_adopt_to_ml(const PangoFontDescription *ptr);
value PangoFontDescription_copy_to_ml(const PangoFontDescription *ptr);
PangoFontDescription *PangoFontDescription_copy_from_ml(value val);

#define PangoFontMetrics_val(val) ((PangoFontMetrics*)ml_gir_record_ptr_val((val), "PangoFontMetrics"))
value PangoFontMetrics_adopt_to_ml(const PangoFontMetrics *ptr);
value PangoFontMetrics_copy_to_ml(const PangoFontMetrics *ptr);
PangoFontMetrics *PangoFontMetrics_copy_from_ml(value val);

PangoGlyphGeometry *PangoGlyphGeometry_from_ml(value val, PangoGlyphGeometry *out);
#define PangoGlyphGeometry_val(val) PangoGlyphGeometry_from_ml((val), &(PangoGlyphGeometry){0})
value PangoGlyphGeometry_adopt_to_ml(const PangoGlyphGeometry *ptr);
value PangoGlyphGeometry_copy_to_ml(const PangoGlyphGeometry *ptr);
PangoGlyphGeometry *PangoGlyphGeometry_copy_from_ml(value val);

PangoGlyphInfo *PangoGlyphInfo_from_ml(value val, PangoGlyphInfo *out);
#define PangoGlyphInfo_val(val) PangoGlyphInfo_from_ml((val), &(PangoGlyphInfo){0})
value PangoGlyphInfo_adopt_to_ml(const PangoGlyphInfo *ptr);
value PangoGlyphInfo_copy_to_ml(const PangoGlyphInfo *ptr);
PangoGlyphInfo *PangoGlyphInfo_copy_from_ml(value val);

#define PangoGlyphItem_val(val) ((PangoGlyphItem*)ml_gir_record_ptr_val((val), "PangoGlyphItem"))
value PangoGlyphItem_adopt_to_ml(const PangoGlyphItem *ptr);
value PangoGlyphItem_copy_to_ml(const PangoGlyphItem *ptr);
PangoGlyphItem *PangoGlyphItem_copy_from_ml(value val);

#if PANGO_VERSION_CHECK(1,22,0)
#define PangoGlyphItemIter_val(val) ((PangoGlyphItemIter*)ml_gir_record_ptr_val((val), "PangoGlyphItemIter"))
value PangoGlyphItemIter_adopt_to_ml(const PangoGlyphItemIter *ptr);
value PangoGlyphItemIter_copy_to_ml(const PangoGlyphItemIter *ptr);
PangoGlyphItemIter *PangoGlyphItemIter_copy_from_ml(value val);
#endif

#define PangoGlyphString_val(val) ((PangoGlyphString*)ml_gir_record_ptr_val((val), "PangoGlyphString"))
value PangoGlyphString_adopt_to_ml(const PangoGlyphString *ptr);
value PangoGlyphString_copy_to_ml(const PangoGlyphString *ptr);
PangoGlyphString *PangoGlyphString_copy_from_ml(value val);

PangoGlyphVisAttr *PangoGlyphVisAttr_from_ml(value val, PangoGlyphVisAttr *out);
#define PangoGlyphVisAttr_val(val) PangoGlyphVisAttr_from_ml((val), &(PangoGlyphVisAttr){0})
value PangoGlyphVisAttr_adopt_to_ml(const PangoGlyphVisAttr *ptr);
value PangoGlyphVisAttr_copy_to_ml(const PangoGlyphVisAttr *ptr);
PangoGlyphVisAttr *PangoGlyphVisAttr_copy_from_ml(value val);

#define PangoItem_val(val) ((PangoItem*)ml_gir_record_ptr_val((val), "PangoItem"))
value PangoItem_adopt_to_ml(const PangoItem *ptr);
value PangoItem_copy_to_ml(const PangoItem *ptr);
PangoItem *PangoItem_copy_from_ml(value val);

#define PangoLanguage_val(val) ((PangoLanguage*)ml_gir_record_ptr_val((val), "PangoLanguage"))
value PangoLanguage_adopt_to_ml(const PangoLanguage *ptr);
value PangoLanguage_copy_to_ml(const PangoLanguage *ptr);
PangoLanguage *PangoLanguage_copy_from_ml(value val);

#define PangoLayoutIter_val(val) ((PangoLayoutIter*)ml_gir_record_ptr_val((val), "PangoLayoutIter"))
value PangoLayoutIter_adopt_to_ml(const PangoLayoutIter *ptr);
value PangoLayoutIter_copy_to_ml(const PangoLayoutIter *ptr);
PangoLayoutIter *PangoLayoutIter_copy_from_ml(value val);

#define PangoLayoutLine_val(val) ((PangoLayoutLine*)ml_gir_record_ptr_val((val), "PangoLayoutLine"))
value PangoLayoutLine_adopt_to_ml(const PangoLayoutLine *ptr);
value PangoLayoutLine_copy_to_ml(const PangoLayoutLine *ptr);
PangoLayoutLine *PangoLayoutLine_copy_from_ml(value val);

PangoLogAttr *PangoLogAttr_from_ml(value val, PangoLogAttr *out);
#define PangoLogAttr_val(val) PangoLogAttr_from_ml((val), &(PangoLogAttr){0})
value PangoLogAttr_adopt_to_ml(const PangoLogAttr *ptr);
value PangoLogAttr_copy_to_ml(const PangoLogAttr *ptr);
PangoLogAttr *PangoLogAttr_copy_from_ml(value val);

#if PANGO_VERSION_CHECK(1,6,0)
PangoMatrix *PangoMatrix_from_ml(value val, PangoMatrix *out);
#define PangoMatrix_val(val) PangoMatrix_from_ml((val), &(PangoMatrix){0})
value PangoMatrix_adopt_to_ml(const PangoMatrix *ptr);
value PangoMatrix_copy_to_ml(const PangoMatrix *ptr);
PangoMatrix *PangoMatrix_copy_from_ml(value val);
#endif

PangoRectangle *PangoRectangle_from_ml(value val, PangoRectangle *out);
#define PangoRectangle_val(val) PangoRectangle_from_ml((val), &(PangoRectangle){0})
value PangoRectangle_adopt_to_ml(const PangoRectangle *ptr);
value PangoRectangle_copy_to_ml(const PangoRectangle *ptr);
PangoRectangle *PangoRectangle_copy_from_ml(value val);

#define PangoScriptIter_val(val) ((PangoScriptIter*)ml_gir_record_ptr_val((val), "PangoScriptIter"))
value PangoScriptIter_adopt_to_ml(const PangoScriptIter *ptr);
value PangoScriptIter_copy_to_ml(const PangoScriptIter *ptr);
PangoScriptIter *PangoScriptIter_copy_from_ml(value val);

#define PangoTabArray_val(val) ((PangoTabArray*)ml_gir_record_ptr_val((val), "PangoTabArray"))
value PangoTabArray_adopt_to_ml(const PangoTabArray *ptr);
value PangoTabArray_copy_to_ml(const PangoTabArray *ptr);
PangoTabArray *PangoTabArray_copy_from_ml(value val);

/* Const-safe string extraction for setters */
#define ML_DECL_CONST_STRING(name, expr) const gchar *name = (const gchar *)(expr)

/* Note: Res_Ok, Res_Error, ValUnit, and Val_GError are defined in wrappers.h */

/* Forward declarations for enum converters */
value Val_PangoAlignment(PangoAlignment val);
PangoAlignment PangoAlignment_val(value val);
value Val_PangoAttrType(PangoAttrType val);
PangoAttrType PangoAttrType_val(value val);
#if PANGO_VERSION_CHECK(1,50,0)
value Val_PangoBaselineShift(PangoBaselineShift val);
PangoBaselineShift PangoBaselineShift_val(value val);
#endif
#if PANGO_VERSION_CHECK(1,22,0)
value Val_PangoBidiType(PangoBidiType val);
PangoBidiType PangoBidiType_val(value val);
#endif
value Val_PangoCoverageLevel(PangoCoverageLevel val);
PangoCoverageLevel PangoCoverageLevel_val(value val);
value Val_PangoDirection(PangoDirection val);
PangoDirection PangoDirection_val(value val);
value Val_PangoEllipsizeMode(PangoEllipsizeMode val);
PangoEllipsizeMode PangoEllipsizeMode_val(value val);
#if PANGO_VERSION_CHECK(1,57,0)
value Val_PangoFontColor(PangoFontColor val);
PangoFontColor PangoFontColor_val(value val);
#endif
#if PANGO_VERSION_CHECK(1,50,0)
value Val_PangoFontScale(PangoFontScale val);
PangoFontScale PangoFontScale_val(value val);
#endif
#if PANGO_VERSION_CHECK(1,16,0)
value Val_PangoGravity(PangoGravity val);
PangoGravity PangoGravity_val(value val);
#endif
#if PANGO_VERSION_CHECK(1,16,0)
value Val_PangoGravityHint(PangoGravityHint val);
PangoGravityHint PangoGravityHint_val(value val);
#endif
#if PANGO_VERSION_CHECK(1,50,0)
value Val_PangoLayoutDeserializeError(PangoLayoutDeserializeError val);
PangoLayoutDeserializeError PangoLayoutDeserializeError_val(value val);
#endif
#if PANGO_VERSION_CHECK(1,46,0)
value Val_PangoOverline(PangoOverline val);
PangoOverline PangoOverline_val(value val);
#endif
#if PANGO_VERSION_CHECK(1,8,0)
value Val_PangoRenderPart(PangoRenderPart val);
PangoRenderPart PangoRenderPart_val(value val);
#endif
value Val_PangoScript(PangoScript val);
PangoScript PangoScript_val(value val);
value Val_PangoStretch(PangoStretch val);
PangoStretch PangoStretch_val(value val);
value Val_PangoStyle(PangoStyle val);
PangoStyle PangoStyle_val(value val);
value Val_PangoTabAlign(PangoTabAlign val);
PangoTabAlign PangoTabAlign_val(value val);
#if PANGO_VERSION_CHECK(1,50,0)
value Val_PangoTextTransform(PangoTextTransform val);
PangoTextTransform PangoTextTransform_val(value val);
#endif
value Val_PangoUnderline(PangoUnderline val);
PangoUnderline PangoUnderline_val(value val);
value Val_PangoVariant(PangoVariant val);
PangoVariant PangoVariant_val(value val);
value Val_PangoWeight(PangoWeight val);
PangoWeight PangoWeight_val(value val);
value Val_PangoWrapMode(PangoWrapMode val);
PangoWrapMode PangoWrapMode_val(value val);

/* Forward declarations for bitfield converters */
value Val_PangoFontMask(PangoFontMask flags);
PangoFontMask PangoFontMask_val(value list);
#if PANGO_VERSION_CHECK(1,50,0)
value Val_PangoLayoutDeserializeFlags(PangoLayoutDeserializeFlags flags);
PangoLayoutDeserializeFlags PangoLayoutDeserializeFlags_val(value list);
#endif
#if PANGO_VERSION_CHECK(1,50,0)
value Val_PangoLayoutSerializeFlags(PangoLayoutSerializeFlags flags);
PangoLayoutSerializeFlags PangoLayoutSerializeFlags_val(value list);
#endif
#if PANGO_VERSION_CHECK(1,44,0)
value Val_PangoShapeFlags(PangoShapeFlags flags);
PangoShapeFlags PangoShapeFlags_val(value list);
#endif
#if PANGO_VERSION_CHECK(1,44,0)
value Val_PangoShowFlags(PangoShowFlags flags);
PangoShowFlags PangoShowFlags_val(value list);
#endif


#include "pango_core.h"

#endif /* _pango_decls_h_ */
