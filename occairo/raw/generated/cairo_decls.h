/* GENERATED CODE - DO NOT EDIT */
/* Forward declarations for generated enum, bitfield, class and record converters */

#ifndef _cairo_decls_h_
#define _cairo_decls_h_

#include <cairo-gobject.h>
#include <caml/mlvalues.h>

/* Class-specific conversion macros (shared) */
/* Interface-specific conversion macros (shared) */
/* Record converters. X_copy_to_ml copies a record C keeps, X_adopt_to_ml
   takes over one the caller owns, and X_static_to_ml wraps one that C owns
   for the life of the program. X_val lends a record to C, and
   X_copy_from_ml gives C a copy to keep. */
#define cairo_t_val(val) ((cairo_t*)ml_gir_record_ptr_val((val), "cairo_t"))
value cairo_t_adopt_to_ml(const cairo_t *ptr);
value cairo_t_copy_to_ml(const cairo_t *ptr);
cairo_t *cairo_t_copy_from_ml(value val);

#define cairo_device_t_val(val) ((cairo_device_t*)ml_gir_record_ptr_val((val), "cairo_device_t"))
value cairo_device_t_adopt_to_ml(const cairo_device_t *ptr);
value cairo_device_t_copy_to_ml(const cairo_device_t *ptr);
cairo_device_t *cairo_device_t_copy_from_ml(value val);

#define cairo_surface_t_val(val) ((cairo_surface_t*)ml_gir_record_ptr_val((val), "cairo_surface_t"))
value cairo_surface_t_adopt_to_ml(const cairo_surface_t *ptr);
value cairo_surface_t_copy_to_ml(const cairo_surface_t *ptr);
cairo_surface_t *cairo_surface_t_copy_from_ml(value val);

#define cairo_matrix_t_val(val) ((cairo_matrix_t*)ml_gir_record_ptr_val((val), "cairo_matrix_t"))
value cairo_matrix_t_adopt_to_ml(const cairo_matrix_t *ptr);

#define cairo_pattern_t_val(val) ((cairo_pattern_t*)ml_gir_record_ptr_val((val), "cairo_pattern_t"))
value cairo_pattern_t_adopt_to_ml(const cairo_pattern_t *ptr);
value cairo_pattern_t_copy_to_ml(const cairo_pattern_t *ptr);
cairo_pattern_t *cairo_pattern_t_copy_from_ml(value val);

#define cairo_region_t_val(val) ((cairo_region_t*)ml_gir_record_ptr_val((val), "cairo_region_t"))
value cairo_region_t_adopt_to_ml(const cairo_region_t *ptr);
value cairo_region_t_copy_to_ml(const cairo_region_t *ptr);
cairo_region_t *cairo_region_t_copy_from_ml(value val);

#define cairo_font_options_t_val(val) ((cairo_font_options_t*)ml_gir_record_ptr_val((val), "cairo_font_options_t"))
value cairo_font_options_t_adopt_to_ml(const cairo_font_options_t *ptr);
value cairo_font_options_t_copy_to_ml(const cairo_font_options_t *ptr);
cairo_font_options_t *cairo_font_options_t_copy_from_ml(value val);

#define cairo_font_face_t_val(val) ((cairo_font_face_t*)ml_gir_record_ptr_val((val), "cairo_font_face_t"))
value cairo_font_face_t_adopt_to_ml(const cairo_font_face_t *ptr);
value cairo_font_face_t_copy_to_ml(const cairo_font_face_t *ptr);
cairo_font_face_t *cairo_font_face_t_copy_from_ml(value val);

#define cairo_scaled_font_t_val(val) ((cairo_scaled_font_t*)ml_gir_record_ptr_val((val), "cairo_scaled_font_t"))
value cairo_scaled_font_t_adopt_to_ml(const cairo_scaled_font_t *ptr);
value cairo_scaled_font_t_copy_to_ml(const cairo_scaled_font_t *ptr);
cairo_scaled_font_t *cairo_scaled_font_t_copy_from_ml(value val);

#define cairo_path_t_val(val) ((cairo_path_t*)ml_gir_record_ptr_val((val), "cairo_path_t"))
value cairo_path_t_adopt_to_ml(const cairo_path_t *ptr);

cairo_rectangle_t *cairo_rectangle_t_from_ml(value val, cairo_rectangle_t *out);
#define cairo_rectangle_t_val(val) cairo_rectangle_t_from_ml((val), &(cairo_rectangle_t){0})
value cairo_rectangle_t_adopt_to_ml(const cairo_rectangle_t *ptr);
value cairo_rectangle_t_copy_to_ml(const cairo_rectangle_t *ptr);
cairo_rectangle_t *cairo_rectangle_t_copy_from_ml(value val);

cairo_rectangle_int_t *cairo_rectangle_int_t_from_ml(value val, cairo_rectangle_int_t *out);
#define cairo_rectangle_int_t_val(val) cairo_rectangle_int_t_from_ml((val), &(cairo_rectangle_int_t){0})
value cairo_rectangle_int_t_adopt_to_ml(const cairo_rectangle_int_t *ptr);
value cairo_rectangle_int_t_copy_to_ml(const cairo_rectangle_int_t *ptr);
cairo_rectangle_int_t *cairo_rectangle_int_t_copy_from_ml(value val);

#if CAIRO_VERSION >= CAIRO_VERSION_ENCODE(1,18,0)
cairo_glyph_t *cairo_glyph_t_from_ml(value val, cairo_glyph_t *out);
#define cairo_glyph_t_val(val) cairo_glyph_t_from_ml((val), &(cairo_glyph_t){0})
value cairo_glyph_t_adopt_to_ml(const cairo_glyph_t *ptr);
value cairo_glyph_t_copy_to_ml(const cairo_glyph_t *ptr);
cairo_glyph_t *cairo_glyph_t_copy_from_ml(value val);
#endif

#if CAIRO_VERSION >= CAIRO_VERSION_ENCODE(1,18,0)
cairo_text_cluster_t *cairo_text_cluster_t_from_ml(value val, cairo_text_cluster_t *out);
#define cairo_text_cluster_t_val(val) cairo_text_cluster_t_from_ml((val), &(cairo_text_cluster_t){0})
value cairo_text_cluster_t_adopt_to_ml(const cairo_text_cluster_t *ptr);
value cairo_text_cluster_t_copy_to_ml(const cairo_text_cluster_t *ptr);
cairo_text_cluster_t *cairo_text_cluster_t_copy_from_ml(value val);
#endif

/* Const-safe string extraction for setters */
#define ML_DECL_CONST_STRING(name, expr) const gchar *name = (const gchar *)(expr)

/* Note: Res_Ok, Res_Error, ValUnit, and Val_GError are defined in wrappers.h */

/* Forward declarations for enum converters */
value Val_cairoStatus(cairo_status_t val);
cairo_status_t cairoStatus_val(value val);
value Val_cairoContent(cairo_content_t val);
cairo_content_t cairoContent_val(value val);
value Val_cairoOperator(cairo_operator_t val);
cairo_operator_t cairoOperator_val(value val);
value Val_cairoAntialias(cairo_antialias_t val);
cairo_antialias_t cairoAntialias_val(value val);
value Val_cairoFillRule(cairo_fill_rule_t val);
cairo_fill_rule_t cairoFillRule_val(value val);
value Val_cairoLineCap(cairo_line_cap_t val);
cairo_line_cap_t cairoLineCap_val(value val);
value Val_cairoLineJoin(cairo_line_join_t val);
cairo_line_join_t cairoLineJoin_val(value val);
value Val_cairoTextClusterFlags(cairo_text_cluster_flags_t val);
cairo_text_cluster_flags_t cairoTextClusterFlags_val(value val);
value Val_cairoFontSlant(cairo_font_slant_t val);
cairo_font_slant_t cairoFontSlant_val(value val);
value Val_cairoFontWeight(cairo_font_weight_t val);
cairo_font_weight_t cairoFontWeight_val(value val);
value Val_cairoSubpixelOrder(cairo_subpixel_order_t val);
cairo_subpixel_order_t cairoSubpixelOrder_val(value val);
value Val_cairoHintStyle(cairo_hint_style_t val);
cairo_hint_style_t cairoHintStyle_val(value val);
value Val_cairoHintMetrics(cairo_hint_metrics_t val);
cairo_hint_metrics_t cairoHintMetrics_val(value val);
value Val_cairoFontType(cairo_font_type_t val);
cairo_font_type_t cairoFontType_val(value val);
value Val_cairoPathDataType(cairo_path_data_type_t val);
cairo_path_data_type_t cairoPathDataType_val(value val);
value Val_cairoDeviceType(cairo_device_type_t val);
cairo_device_type_t cairoDeviceType_val(value val);
value Val_cairoSurfaceType(cairo_surface_type_t val);
cairo_surface_type_t cairoSurfaceType_val(value val);
value Val_cairoFormat(cairo_format_t val);
cairo_format_t cairoFormat_val(value val);
value Val_cairoPatternType(cairo_pattern_type_t val);
cairo_pattern_type_t cairoPatternType_val(value val);
value Val_cairoExtend(cairo_extend_t val);
cairo_extend_t cairoExtend_val(value val);
value Val_cairoFilter(cairo_filter_t val);
cairo_filter_t cairoFilter_val(value val);
value Val_cairoRegionOverlap(cairo_region_overlap_t val);
cairo_region_overlap_t cairoRegionOverlap_val(value val);


#include "cairo_core.h"

#endif /* _cairo_decls_h_ */
