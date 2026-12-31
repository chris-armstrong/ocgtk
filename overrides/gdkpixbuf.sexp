(overrides
  (library "GdkPixbuf")

  ;; Internal types not in public GdkPixbuf headers — their C types are
  ;; not declared in gdk-pixbuf.h, causing gdkpixbuf_decls.h to fail
  (class PixbufNonAnim (ignore))
  (record PixbufModule (ignore))
  (record PixbufModulePattern (ignore))

  ;; The struct is only in the header for programs that define
  ;; GDK_PIXBUF_ENABLE_BACKEND. There are methods that read these fields.
  (record PixbufFormat
    (field flags (ignore))
    (field disabled (ignore))
  )

  (enumeration InterpType
    (member hyper (version "2.38"))
  )

  (bitfield PixbufFormatFlags
    (member threadsafe (version "2.28"))
  )
)
