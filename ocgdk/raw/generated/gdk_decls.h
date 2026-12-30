/* GENERATED CODE - DO NOT EDIT */
/* Forward declarations for generated enum, bitfield, class and record converters */

#ifndef _gdk_decls_h_
#define _gdk_decls_h_

#include <gdk/gdk.h>
#include <caml/mlvalues.h>

/* Dependency headers for cross-namespace types */
#include "gdkpixbuf_decls.h"
#include "gio_decls.h"
#include "pango_decls.h"
#include "pangocairo_decls.h"
#include "cairo_decls.h"

/* Class-specific conversion macros (shared) */
#ifndef Val_GdkAppLaunchContext
#define GdkAppLaunchContext_val(val) ((GdkAppLaunchContext*)ml_gobject_ext_of_val(val))
#define Val_GdkAppLaunchContext(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkAppLaunchContext */

#ifndef Val_GdkButtonEvent
#define GdkButtonEvent_val(val) ((GdkButtonEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkButtonEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkButtonEvent */

#ifndef Val_GdkCairoContext
#define GdkCairoContext_val(val) ((GdkCairoContext*)ml_gobject_ext_of_val(val))
#define Val_GdkCairoContext(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkCairoContext */

#if GTK_CHECK_VERSION(4,16,0)
#ifndef Val_GdkCicpParams
#define GdkCicpParams_val(val) ((GdkCicpParams*)ml_gobject_ext_of_val(val))
#define Val_GdkCicpParams(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkCicpParams */

#endif
#ifndef Val_GdkClipboard
#define GdkClipboard_val(val) ((GdkClipboard*)ml_gobject_ext_of_val(val))
#define Val_GdkClipboard(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkClipboard */

#ifndef Val_GdkContentDeserializer
#define GdkContentDeserializer_val(val) ((GdkContentDeserializer*)ml_gobject_ext_of_val(val))
#define Val_GdkContentDeserializer(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkContentDeserializer */

#ifndef Val_GdkContentProvider
#define GdkContentProvider_val(val) ((GdkContentProvider*)ml_gobject_ext_of_val(val))
#define Val_GdkContentProvider(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkContentProvider */

#ifndef Val_GdkContentSerializer
#define GdkContentSerializer_val(val) ((GdkContentSerializer*)ml_gobject_ext_of_val(val))
#define Val_GdkContentSerializer(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkContentSerializer */

#ifndef Val_GdkCrossingEvent
#define GdkCrossingEvent_val(val) ((GdkCrossingEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkCrossingEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkCrossingEvent */

#ifndef Val_GdkCursor
#define GdkCursor_val(val) ((GdkCursor*)ml_gobject_ext_of_val(val))
#define Val_GdkCursor(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkCursor */

#ifndef Val_GdkDNDEvent
#define GdkDNDEvent_val(val) ((GdkDNDEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkDNDEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDNDEvent */

#ifndef Val_GdkDeleteEvent
#define GdkDeleteEvent_val(val) ((GdkDeleteEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkDeleteEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDeleteEvent */

#ifndef Val_GdkDevice
#define GdkDevice_val(val) ((GdkDevice*)ml_gobject_ext_of_val(val))
#define Val_GdkDevice(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDevice */

#ifndef Val_GdkDeviceTool
#define GdkDeviceTool_val(val) ((GdkDeviceTool*)ml_gobject_ext_of_val(val))
#define Val_GdkDeviceTool(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDeviceTool */

#ifndef Val_GdkDisplay
#define GdkDisplay_val(val) ((GdkDisplay*)ml_gobject_ext_of_val(val))
#define Val_GdkDisplay(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDisplay */

#ifndef Val_GdkDisplayManager
#define GdkDisplayManager_val(val) ((GdkDisplayManager*)ml_gobject_ext_of_val(val))
#define Val_GdkDisplayManager(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDisplayManager */

#if GTK_CHECK_VERSION(4,14,0)
#ifndef Val_GdkDmabufTexture
#define GdkDmabufTexture_val(val) ((GdkDmabufTexture*)ml_gobject_ext_of_val(val))
#define Val_GdkDmabufTexture(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDmabufTexture */

#endif
#if GTK_CHECK_VERSION(4,14,0)
#ifndef Val_GdkDmabufTextureBuilder
#define GdkDmabufTextureBuilder_val(val) ((GdkDmabufTextureBuilder*)ml_gobject_ext_of_val(val))
#define Val_GdkDmabufTextureBuilder(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDmabufTextureBuilder */

#endif
#ifndef Val_GdkDrag
#define GdkDrag_val(val) ((GdkDrag*)ml_gobject_ext_of_val(val))
#define Val_GdkDrag(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDrag */

#ifndef Val_GdkDrawContext
#define GdkDrawContext_val(val) ((GdkDrawContext*)ml_gobject_ext_of_val(val))
#define Val_GdkDrawContext(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDrawContext */

#ifndef Val_GdkDrop
#define GdkDrop_val(val) ((GdkDrop*)ml_gobject_ext_of_val(val))
#define Val_GdkDrop(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDrop */

#ifndef Val_GdkEvent
#define GdkEvent_val(val) ((GdkEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkEvent */

#ifndef Val_GdkFocusEvent
#define GdkFocusEvent_val(val) ((GdkFocusEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkFocusEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkFocusEvent */

#ifndef Val_GdkFrameClock
#define GdkFrameClock_val(val) ((GdkFrameClock*)ml_gobject_ext_of_val(val))
#define Val_GdkFrameClock(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkFrameClock */

#ifndef Val_GdkGLContext
#define GdkGLContext_val(val) ((GdkGLContext*)ml_gobject_ext_of_val(val))
#define Val_GdkGLContext(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkGLContext */

#ifndef Val_GdkGLTexture
#define GdkGLTexture_val(val) ((GdkGLTexture*)ml_gobject_ext_of_val(val))
#define Val_GdkGLTexture(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkGLTexture */

#if GTK_CHECK_VERSION(4,12,0)
#ifndef Val_GdkGLTextureBuilder
#define GdkGLTextureBuilder_val(val) ((GdkGLTextureBuilder*)ml_gobject_ext_of_val(val))
#define Val_GdkGLTextureBuilder(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkGLTextureBuilder */

#endif
#ifndef Val_GdkGrabBrokenEvent
#define GdkGrabBrokenEvent_val(val) ((GdkGrabBrokenEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkGrabBrokenEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkGrabBrokenEvent */

#ifndef Val_GdkKeyEvent
#define GdkKeyEvent_val(val) ((GdkKeyEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkKeyEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkKeyEvent */

#ifndef Val_GdkMemoryTexture
#define GdkMemoryTexture_val(val) ((GdkMemoryTexture*)ml_gobject_ext_of_val(val))
#define Val_GdkMemoryTexture(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkMemoryTexture */

#if GTK_CHECK_VERSION(4,16,0)
#ifndef Val_GdkMemoryTextureBuilder
#define GdkMemoryTextureBuilder_val(val) ((GdkMemoryTextureBuilder*)ml_gobject_ext_of_val(val))
#define Val_GdkMemoryTextureBuilder(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkMemoryTextureBuilder */

#endif
#ifndef Val_GdkMonitor
#define GdkMonitor_val(val) ((GdkMonitor*)ml_gobject_ext_of_val(val))
#define Val_GdkMonitor(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkMonitor */

#ifndef Val_GdkMotionEvent
#define GdkMotionEvent_val(val) ((GdkMotionEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkMotionEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkMotionEvent */

#ifndef Val_GdkPadEvent
#define GdkPadEvent_val(val) ((GdkPadEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkPadEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkPadEvent */

#ifndef Val_GdkProximityEvent
#define GdkProximityEvent_val(val) ((GdkProximityEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkProximityEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkProximityEvent */

#ifndef Val_GdkScrollEvent
#define GdkScrollEvent_val(val) ((GdkScrollEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkScrollEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkScrollEvent */

#ifndef Val_GdkSeat
#define GdkSeat_val(val) ((GdkSeat*)ml_gobject_ext_of_val(val))
#define Val_GdkSeat(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkSeat */

#ifndef Val_GdkSnapshot
#define GdkSnapshot_val(val) ((GdkSnapshot*)ml_gobject_ext_of_val(val))
#define Val_GdkSnapshot(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkSnapshot */

#ifndef Val_GdkSurface
#define GdkSurface_val(val) ((GdkSurface*)ml_gobject_ext_of_val(val))
#define Val_GdkSurface(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkSurface */

#ifndef Val_GdkTexture
#define GdkTexture_val(val) ((GdkTexture*)ml_gobject_ext_of_val(val))
#define Val_GdkTexture(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkTexture */

#ifndef Val_GdkTouchEvent
#define GdkTouchEvent_val(val) ((GdkTouchEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkTouchEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkTouchEvent */

#ifndef Val_GdkTouchpadEvent
#define GdkTouchpadEvent_val(val) ((GdkTouchpadEvent*)ml_gobject_ext_of_val(val))
#define Val_GdkTouchpadEvent(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkTouchpadEvent */

#ifndef Val_GdkVulkanContext
#define GdkVulkanContext_val(val) ((GdkVulkanContext*)ml_gobject_ext_of_val(val))
#define Val_GdkVulkanContext(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkVulkanContext */

/* Interface-specific conversion macros (shared) */
#ifndef Val_GdkDevicePad
#define GdkDevicePad_val(val) ((GdkDevicePad*)ml_gobject_ext_of_val(val))
#define Val_GdkDevicePad(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDevicePad */

#ifndef Val_GdkDragSurface
#define GdkDragSurface_val(val) ((GdkDragSurface*)ml_gobject_ext_of_val(val))
#define Val_GdkDragSurface(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkDragSurface */

#ifndef Val_GdkPaintable
#define GdkPaintable_val(val) ((GdkPaintable*)ml_gobject_ext_of_val(val))
#define Val_GdkPaintable(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkPaintable */

#ifndef Val_GdkPopup
#define GdkPopup_val(val) ((GdkPopup*)ml_gobject_ext_of_val(val))
#define Val_GdkPopup(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkPopup */

#ifndef Val_GdkToplevel
#define GdkToplevel_val(val) ((GdkToplevel*)ml_gobject_ext_of_val(val))
#define Val_GdkToplevel(obj) ((value)(ml_gobject_val_of_ext(obj)))
#endif /* Val_GdkToplevel */

/* Record converters. X_copy_to_ml copies a record C keeps, X_adopt_to_ml
   takes over one the caller owns, and X_static_to_ml wraps one that C owns
   for the life of the program. X_val lends a record to C, and
   X_copy_from_ml gives C a copy to keep. */
#if GTK_CHECK_VERSION(4,16,0)
#define GdkColorState_val(val) ((GdkColorState*)ml_gir_record_ptr_val((val), "GdkColorState"))
value GdkColorState_adopt_to_ml(const GdkColorState *ptr);
value GdkColorState_copy_to_ml(const GdkColorState *ptr);
GdkColorState *GdkColorState_copy_from_ml(value val);
#endif

#define GdkContentFormats_val(val) ((GdkContentFormats*)ml_gir_record_ptr_val((val), "GdkContentFormats"))
value GdkContentFormats_adopt_to_ml(const GdkContentFormats *ptr);
value GdkContentFormats_copy_to_ml(const GdkContentFormats *ptr);
GdkContentFormats *GdkContentFormats_copy_from_ml(value val);

#define GdkContentFormatsBuilder_val(val) ((GdkContentFormatsBuilder*)ml_gir_record_ptr_val((val), "GdkContentFormatsBuilder"))
value GdkContentFormatsBuilder_adopt_to_ml(const GdkContentFormatsBuilder *ptr);
value GdkContentFormatsBuilder_copy_to_ml(const GdkContentFormatsBuilder *ptr);
GdkContentFormatsBuilder *GdkContentFormatsBuilder_copy_from_ml(value val);

#if GTK_CHECK_VERSION(4,14,0)
#define GdkDmabufFormats_val(val) ((GdkDmabufFormats*)ml_gir_record_ptr_val((val), "GdkDmabufFormats"))
value GdkDmabufFormats_adopt_to_ml(const GdkDmabufFormats *ptr);
value GdkDmabufFormats_copy_to_ml(const GdkDmabufFormats *ptr);
GdkDmabufFormats *GdkDmabufFormats_copy_from_ml(value val);
#endif

#if GTK_CHECK_VERSION(4,12,0)
#define GdkDragSurfaceSize_val(val) ((GdkDragSurfaceSize*)ml_gir_record_ptr_val((val), "GdkDragSurfaceSize"))
value GdkDragSurfaceSize_adopt_to_ml(const GdkDragSurfaceSize *ptr);
value GdkDragSurfaceSize_copy_to_ml(const GdkDragSurfaceSize *ptr);
GdkDragSurfaceSize *GdkDragSurfaceSize_copy_from_ml(value val);
#endif

#define GdkEventSequence_val(val) ((GdkEventSequence*)ml_gir_record_ptr_val((val), "GdkEventSequence"))
value GdkEventSequence_adopt_to_ml(const GdkEventSequence *ptr);
value GdkEventSequence_copy_to_ml(const GdkEventSequence *ptr);
GdkEventSequence *GdkEventSequence_copy_from_ml(value val);

#if GTK_CHECK_VERSION(4,6,0)
#define GdkFileList_val(val) ((GdkFileList*)ml_gir_record_ptr_val((val), "GdkFileList"))
value GdkFileList_adopt_to_ml(const GdkFileList *ptr);
value GdkFileList_copy_to_ml(const GdkFileList *ptr);
GdkFileList *GdkFileList_copy_from_ml(value val);
#endif

#define GdkFrameTimings_val(val) ((GdkFrameTimings*)ml_gir_record_ptr_val((val), "GdkFrameTimings"))
value GdkFrameTimings_adopt_to_ml(const GdkFrameTimings *ptr);
value GdkFrameTimings_copy_to_ml(const GdkFrameTimings *ptr);
GdkFrameTimings *GdkFrameTimings_copy_from_ml(value val);

GdkKeymapKey *GdkKeymapKey_from_ml(value val, GdkKeymapKey *out);
#define GdkKeymapKey_val(val) GdkKeymapKey_from_ml((val), &(GdkKeymapKey){0})
value GdkKeymapKey_adopt_to_ml(const GdkKeymapKey *ptr);
value GdkKeymapKey_copy_to_ml(const GdkKeymapKey *ptr);
GdkKeymapKey *GdkKeymapKey_copy_from_ml(value val);

#define GdkPopupLayout_val(val) ((GdkPopupLayout*)ml_gir_record_ptr_val((val), "GdkPopupLayout"))
value GdkPopupLayout_adopt_to_ml(const GdkPopupLayout *ptr);
value GdkPopupLayout_copy_to_ml(const GdkPopupLayout *ptr);
GdkPopupLayout *GdkPopupLayout_copy_from_ml(value val);

GdkRGBA *GdkRGBA_from_ml(value val, GdkRGBA *out);
#define GdkRGBA_val(val) GdkRGBA_from_ml((val), &(GdkRGBA){0})
value GdkRGBA_adopt_to_ml(const GdkRGBA *ptr);
value GdkRGBA_copy_to_ml(const GdkRGBA *ptr);
GdkRGBA *GdkRGBA_copy_from_ml(value val);

GdkRectangle *GdkRectangle_from_ml(value val, GdkRectangle *out);
#define GdkRectangle_val(val) GdkRectangle_from_ml((val), &(GdkRectangle){0})
value GdkRectangle_adopt_to_ml(const GdkRectangle *ptr);
value GdkRectangle_copy_to_ml(const GdkRectangle *ptr);
GdkRectangle *GdkRectangle_copy_from_ml(value val);

#if GTK_CHECK_VERSION(4,10,0)
#define GdkTextureDownloader_val(val) ((GdkTextureDownloader*)ml_gir_record_ptr_val((val), "GdkTextureDownloader"))
value GdkTextureDownloader_adopt_to_ml(const GdkTextureDownloader *ptr);
value GdkTextureDownloader_copy_to_ml(const GdkTextureDownloader *ptr);
GdkTextureDownloader *GdkTextureDownloader_copy_from_ml(value val);
#endif

GdkTimeCoord *GdkTimeCoord_from_ml(value val, GdkTimeCoord *out);
#define GdkTimeCoord_val(val) GdkTimeCoord_from_ml((val), &(GdkTimeCoord){0})
value GdkTimeCoord_adopt_to_ml(const GdkTimeCoord *ptr);
value GdkTimeCoord_copy_to_ml(const GdkTimeCoord *ptr);
GdkTimeCoord *GdkTimeCoord_copy_from_ml(value val);

#define GdkToplevelLayout_val(val) ((GdkToplevelLayout*)ml_gir_record_ptr_val((val), "GdkToplevelLayout"))
value GdkToplevelLayout_adopt_to_ml(const GdkToplevelLayout *ptr);
value GdkToplevelLayout_copy_to_ml(const GdkToplevelLayout *ptr);
GdkToplevelLayout *GdkToplevelLayout_copy_from_ml(value val);

#define GdkToplevelSize_val(val) ((GdkToplevelSize*)ml_gir_record_ptr_val((val), "GdkToplevelSize"))
value GdkToplevelSize_adopt_to_ml(const GdkToplevelSize *ptr);
value GdkToplevelSize_copy_to_ml(const GdkToplevelSize *ptr);
GdkToplevelSize *GdkToplevelSize_copy_from_ml(value val);

/* Const-safe string extraction for setters */
#define ML_DECL_CONST_STRING(name, expr) const gchar *name = (const gchar *)(expr)

/* Note: Res_Ok, Res_Error, ValUnit, and Val_GError are defined in wrappers.h */

/* Forward declarations for enum converters */
value Val_GdkAxisUse(GdkAxisUse val);
GdkAxisUse GdkAxisUse_val(value val);
#if GTK_CHECK_VERSION(4,16,0)
value Val_GdkCicpRange(GdkCicpRange val);
GdkCicpRange GdkCicpRange_val(value val);
#endif
value Val_GdkCrossingMode(GdkCrossingMode val);
GdkCrossingMode GdkCrossingMode_val(value val);
value Val_GdkDevicePadFeature(GdkDevicePadFeature val);
GdkDevicePadFeature GdkDevicePadFeature_val(value val);
value Val_GdkDeviceToolType(GdkDeviceToolType val);
GdkDeviceToolType GdkDeviceToolType_val(value val);
#if GTK_CHECK_VERSION(4,14,0)
value Val_GdkDmabufError(GdkDmabufError val);
GdkDmabufError GdkDmabufError_val(value val);
#endif
value Val_GdkDragCancelReason(GdkDragCancelReason val);
GdkDragCancelReason GdkDragCancelReason_val(value val);
value Val_GdkEventType(GdkEventType val);
GdkEventType GdkEventType_val(value val);
value Val_GdkFullscreenMode(GdkFullscreenMode val);
GdkFullscreenMode GdkFullscreenMode_val(value val);
value Val_GdkGLError(GdkGLError val);
GdkGLError GdkGLError_val(value val);
value Val_GdkGravity(GdkGravity val);
GdkGravity GdkGravity_val(value val);
value Val_GdkInputSource(GdkInputSource val);
GdkInputSource GdkInputSource_val(value val);
value Val_GdkKeyMatch(GdkKeyMatch val);
GdkKeyMatch GdkKeyMatch_val(value val);
value Val_GdkMemoryFormat(GdkMemoryFormat val);
GdkMemoryFormat GdkMemoryFormat_val(value val);
value Val_GdkNotifyType(GdkNotifyType val);
GdkNotifyType GdkNotifyType_val(value val);
value Val_GdkScrollDirection(GdkScrollDirection val);
GdkScrollDirection GdkScrollDirection_val(value val);
#if GTK_CHECK_VERSION(4,20,0)
value Val_GdkScrollRelativeDirection(GdkScrollRelativeDirection val);
GdkScrollRelativeDirection GdkScrollRelativeDirection_val(value val);
#endif
#if GTK_CHECK_VERSION(4,8,0)
value Val_GdkScrollUnit(GdkScrollUnit val);
GdkScrollUnit GdkScrollUnit_val(value val);
#endif
value Val_GdkSubpixelLayout(GdkSubpixelLayout val);
GdkSubpixelLayout GdkSubpixelLayout_val(value val);
value Val_GdkSurfaceEdge(GdkSurfaceEdge val);
GdkSurfaceEdge GdkSurfaceEdge_val(value val);
#if GTK_CHECK_VERSION(4,6,0)
value Val_GdkTextureError(GdkTextureError val);
GdkTextureError GdkTextureError_val(value val);
#endif
#if GTK_CHECK_VERSION(4,4,0)
value Val_GdkTitlebarGesture(GdkTitlebarGesture val);
GdkTitlebarGesture GdkTitlebarGesture_val(value val);
#endif
value Val_GdkTouchpadGesturePhase(GdkTouchpadGesturePhase val);
GdkTouchpadGesturePhase GdkTouchpadGesturePhase_val(value val);
value Val_GdkVulkanError(GdkVulkanError val);
GdkVulkanError GdkVulkanError_val(value val);

/* Forward declarations for bitfield converters */
value Val_GdkAnchorHints(GdkAnchorHints flags);
GdkAnchorHints GdkAnchorHints_val(value list);
value Val_GdkAxisFlags(GdkAxisFlags flags);
GdkAxisFlags GdkAxisFlags_val(value list);
value Val_GdkDragAction(GdkDragAction flags);
GdkDragAction GdkDragAction_val(value list);
value Val_GdkFrameClockPhase(GdkFrameClockPhase flags);
GdkFrameClockPhase GdkFrameClockPhase_val(value list);
#if GTK_CHECK_VERSION(4,6,0)
value Val_GdkGLAPI(GdkGLAPI flags);
GdkGLAPI GdkGLAPI_val(value list);
#endif
value Val_GdkModifierType(GdkModifierType flags);
GdkModifierType GdkModifierType_val(value list);
value Val_GdkPaintableFlags(GdkPaintableFlags flags);
GdkPaintableFlags GdkPaintableFlags_val(value list);
value Val_GdkSeatCapabilities(GdkSeatCapabilities flags);
GdkSeatCapabilities GdkSeatCapabilities_val(value list);
#if GTK_CHECK_VERSION(4,20,0)
value Val_GdkToplevelCapabilities(GdkToplevelCapabilities flags);
GdkToplevelCapabilities GdkToplevelCapabilities_val(value list);
#endif
value Val_GdkToplevelState(GdkToplevelState flags);
GdkToplevelState GdkToplevelState_val(value list);


#include "gdk_core.h"

#endif /* _gdk_decls_h_ */
