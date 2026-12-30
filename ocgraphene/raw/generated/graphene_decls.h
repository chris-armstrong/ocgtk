/* GENERATED CODE - DO NOT EDIT */
/* Forward declarations for generated enum, bitfield, class and record converters */

#ifndef _graphene_decls_h_
#define _graphene_decls_h_

#include <graphene-gobject.h>
#include <caml/mlvalues.h>

/* Class-specific conversion macros (shared) */
/* Interface-specific conversion macros (shared) */
/* Record converters. X_copy_to_ml copies a record C keeps, X_adopt_to_ml
   takes over one the caller owns, and X_static_to_ml wraps one that C owns
   for the life of the program. X_val lends a record to C, and
   X_copy_from_ml gives C a copy to keep. */
#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)
#define graphene_box_t_val(val) ((graphene_box_t*)ml_gir_record_ptr_val((val), "graphene_box_t"))
value graphene_box_t_adopt_to_ml(const graphene_box_t *ptr);
value graphene_box_t_copy_to_ml(const graphene_box_t *ptr);
graphene_box_t *graphene_box_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)
#define graphene_euler_t_val(val) ((graphene_euler_t*)ml_gir_record_ptr_val((val), "graphene_euler_t"))
value graphene_euler_t_adopt_to_ml(const graphene_euler_t *ptr);
value graphene_euler_t_copy_to_ml(const graphene_euler_t *ptr);
graphene_euler_t *graphene_euler_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)
#define graphene_frustum_t_val(val) ((graphene_frustum_t*)ml_gir_record_ptr_val((val), "graphene_frustum_t"))
value graphene_frustum_t_adopt_to_ml(const graphene_frustum_t *ptr);
value graphene_frustum_t_copy_to_ml(const graphene_frustum_t *ptr);
graphene_frustum_t *graphene_frustum_t_copy_from_ml(value val);
#endif

#define graphene_matrix_t_val(val) ((graphene_matrix_t*)ml_gir_record_ptr_val((val), "graphene_matrix_t"))
value graphene_matrix_t_adopt_to_ml(const graphene_matrix_t *ptr);
value graphene_matrix_t_copy_to_ml(const graphene_matrix_t *ptr);
graphene_matrix_t *graphene_matrix_t_copy_from_ml(value val);

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)
#define graphene_plane_t_val(val) ((graphene_plane_t*)ml_gir_record_ptr_val((val), "graphene_plane_t"))
value graphene_plane_t_adopt_to_ml(const graphene_plane_t *ptr);
value graphene_plane_t_copy_to_ml(const graphene_plane_t *ptr);
graphene_plane_t *graphene_plane_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)
graphene_point_t *graphene_point_t_from_ml(value val, graphene_point_t *out);
#define graphene_point_t_val(val) graphene_point_t_from_ml((val), &(graphene_point_t){0})
value graphene_point_t_adopt_to_ml(const graphene_point_t *ptr);
value graphene_point_t_copy_to_ml(const graphene_point_t *ptr);
graphene_point_t *graphene_point_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)
graphene_point3d_t *graphene_point3d_t_from_ml(value val, graphene_point3d_t *out);
#define graphene_point3d_t_val(val) graphene_point3d_t_from_ml((val), &(graphene_point3d_t){0})
value graphene_point3d_t_adopt_to_ml(const graphene_point3d_t *ptr);
value graphene_point3d_t_copy_to_ml(const graphene_point3d_t *ptr);
graphene_point3d_t *graphene_point3d_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)
#define graphene_quad_t_val(val) ((graphene_quad_t*)ml_gir_record_ptr_val((val), "graphene_quad_t"))
value graphene_quad_t_adopt_to_ml(const graphene_quad_t *ptr);
value graphene_quad_t_copy_to_ml(const graphene_quad_t *ptr);
graphene_quad_t *graphene_quad_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)
#define graphene_quaternion_t_val(val) ((graphene_quaternion_t*)ml_gir_record_ptr_val((val), "graphene_quaternion_t"))
value graphene_quaternion_t_adopt_to_ml(const graphene_quaternion_t *ptr);
value graphene_quaternion_t_copy_to_ml(const graphene_quaternion_t *ptr);
graphene_quaternion_t *graphene_quaternion_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,4,0)
#define graphene_ray_t_val(val) ((graphene_ray_t*)ml_gir_record_ptr_val((val), "graphene_ray_t"))
value graphene_ray_t_adopt_to_ml(const graphene_ray_t *ptr);
value graphene_ray_t_copy_to_ml(const graphene_ray_t *ptr);
graphene_ray_t *graphene_ray_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)
graphene_rect_t *graphene_rect_t_from_ml(value val, graphene_rect_t *out);
#define graphene_rect_t_val(val) graphene_rect_t_from_ml((val), &(graphene_rect_t){0})
value graphene_rect_t_adopt_to_ml(const graphene_rect_t *ptr);
value graphene_rect_t_copy_to_ml(const graphene_rect_t *ptr);
graphene_rect_t *graphene_rect_t_copy_from_ml(value val);
#endif

#define graphene_simd4f_t_val(val) ((graphene_simd4f_t*)ml_gir_record_ptr_val((val), "graphene_simd4f_t"))
value graphene_simd4f_t_adopt_to_ml(const graphene_simd4f_t *ptr);
value graphene_simd4f_t_copy_to_ml(const graphene_simd4f_t *ptr);
graphene_simd4f_t *graphene_simd4f_t_copy_from_ml(value val);

#define graphene_simd4x4f_t_val(val) ((graphene_simd4x4f_t*)ml_gir_record_ptr_val((val), "graphene_simd4x4f_t"))
value graphene_simd4x4f_t_adopt_to_ml(const graphene_simd4x4f_t *ptr);
value graphene_simd4x4f_t_copy_to_ml(const graphene_simd4x4f_t *ptr);
graphene_simd4x4f_t *graphene_simd4x4f_t_copy_from_ml(value val);

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,0,0)
graphene_size_t *graphene_size_t_from_ml(value val, graphene_size_t *out);
#define graphene_size_t_val(val) graphene_size_t_from_ml((val), &(graphene_size_t){0})
value graphene_size_t_adopt_to_ml(const graphene_size_t *ptr);
value graphene_size_t_copy_to_ml(const graphene_size_t *ptr);
graphene_size_t *graphene_size_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)
#define graphene_sphere_t_val(val) ((graphene_sphere_t*)ml_gir_record_ptr_val((val), "graphene_sphere_t"))
value graphene_sphere_t_adopt_to_ml(const graphene_sphere_t *ptr);
value graphene_sphere_t_copy_to_ml(const graphene_sphere_t *ptr);
graphene_sphere_t *graphene_sphere_t_copy_from_ml(value val);
#endif

#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)
#define graphene_triangle_t_val(val) ((graphene_triangle_t*)ml_gir_record_ptr_val((val), "graphene_triangle_t"))
value graphene_triangle_t_adopt_to_ml(const graphene_triangle_t *ptr);
value graphene_triangle_t_copy_to_ml(const graphene_triangle_t *ptr);
graphene_triangle_t *graphene_triangle_t_copy_from_ml(value val);
#endif

#define graphene_vec2_t_val(val) ((graphene_vec2_t*)ml_gir_record_ptr_val((val), "graphene_vec2_t"))
value graphene_vec2_t_adopt_to_ml(const graphene_vec2_t *ptr);
value graphene_vec2_t_copy_to_ml(const graphene_vec2_t *ptr);
graphene_vec2_t *graphene_vec2_t_copy_from_ml(value val);

#define graphene_vec3_t_val(val) ((graphene_vec3_t*)ml_gir_record_ptr_val((val), "graphene_vec3_t"))
value graphene_vec3_t_adopt_to_ml(const graphene_vec3_t *ptr);
value graphene_vec3_t_copy_to_ml(const graphene_vec3_t *ptr);
graphene_vec3_t *graphene_vec3_t_copy_from_ml(value val);

#define graphene_vec4_t_val(val) ((graphene_vec4_t*)ml_gir_record_ptr_val((val), "graphene_vec4_t"))
value graphene_vec4_t_adopt_to_ml(const graphene_vec4_t *ptr);
value graphene_vec4_t_copy_to_ml(const graphene_vec4_t *ptr);
graphene_vec4_t *graphene_vec4_t_copy_from_ml(value val);

/* Const-safe string extraction for setters */
#define ML_DECL_CONST_STRING(name, expr) const gchar *name = (const gchar *)(expr)

/* Note: Res_Ok, Res_Error, ValUnit, and Val_GError are defined in wrappers.h */

/* Forward declarations for enum converters */
#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,2,0)
value Val_GrapheneEulerOrder(graphene_euler_order_t val);
graphene_euler_order_t GrapheneEulerOrder_val(value val);
#endif
#if GRAPHENE_VERSION >= GRAPHENE_ENCODE_VERSION(1,10,0)
value Val_GrapheneRayIntersectionKind(graphene_ray_intersection_kind_t val);
graphene_ray_intersection_kind_t GrapheneRayIntersectionKind_val(value val);
#endif


#include "graphene_core.h"

#endif /* _graphene_decls_h_ */
