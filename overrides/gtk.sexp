(overrides
  (library "Gtk")

  ;; GIR doesn't tag these two members with a `version` attribute even though
  ;; they postdate the enum's baseline (confirmed via GTK gitlab source
  ;; history: builder_trace landed in gtkdebug.h in the 4.18.0 cycle, dial
  ;; landed in gtkpadcontroller.h in the 4.20.0 cycle).
  (bitfield DebugFlags
     (member builder_trace (version "4.18"))
     )
  (enumeration PadActionType
     (member dial (version "4.20"))
     )

  ;; Migrated from exclude_list.ml should_skip_class skip_list
  (class PrintJob (ignore))
  (class PrintUnixDialog (ignore))
  (class PageSetupUnixDialog (ignore))
  (class Printer (ignore))
  ;; PrintCapabilities (bitfield) and License (enum) were never generated on main
  ;; (they were skipped at parse time by is_platform_specific_type guard)
  (bitfield PrintCapabilities (ignore))
  (enumeration License (ignore))

  ;; PrintBackend is an internal GTK type not in public headers
  (record PrintBackend (ignore))
  ; GTK's check of the arguments is inverted (seen in 4.14 to 4.24): it returns
  ; NULL unless the array is empty. new_from_list works.
  (record AccessibleList (constructor new_from_array (ignore)))

  (record PadActionEntry
    (field label (non_null))
    (field action_name (non_null))
  )
  (record RecentData
    (field mime_type (non_null))
    (field app_name (non_null))
    (field app_exec (non_null))
    (field is_private (default false))
  )
  ;; [data] is a pointer for the caller's own use.
  (record RequestedSize (field data (ignore)))

  ;; Migrated from filtering.ml property_exclude_list
  (class IconPaintable
    (property is-symbolic (ignore))
  )

  ;; text-transform uses PangoTextTransform (Pango >= 1.50). The GTK version
  ;; guard (#if GTK_CHECK_VERSION(4,6,0)) is not sufficient because CentOS 9
  ;; ships GTK >= 4.6 with Pango < 1.50. Use a cross-namespace pango version
  ;; guard so the stub is compiled only when Pango 1.50+ is available.
  (class TextTag
    (property text-transform (version (pango "1.50")))
  )

  ;; It keeps a pointer to the string, which OCaml can move or free. [set_name]
  ;; copies it.
  (class EventController (method set_static_name (ignore)))

  ;; An iterator points into a tree that belongs to its buffer. The tree is freed
  ;; with the buffer, so the iterator has to keep the buffer alive.
  (record TextIter (keeps_alive get_buffer))

  ;; The comment in GTK's source doesn't say who owns the result, so GIR gets
  ;; the default for a non-const pointer. The function returns its own pointer.
  (class DropTargetAsync (method get_formats (transfer none)))

  ;; Migrated from exclude_list.ml variadic_function_exclude_list
  ;; These are class methods (matched by GIR method name, not c_identifier)
  ;; GIR does not say that [len] is the length of a string.
  (class TextBuffer
    (method insert (parameter len (length_of text)))
    (method insert_at_cursor (parameter len (length_of text)))
    (method insert_interactive (parameter len (length_of text)))
    (method insert_interactive_at_cursor (parameter len (length_of text)))
    (method insert_markup (parameter len (length_of markup)))
    (method set_text (parameter len (length_of text)))
    (method insert_with_tags (ignore))
    (method insert_with_tags_by_name (ignore))
    (method create_tag (ignore))
  )

  ;; Migrated from exclude_list.ml function_exclude_list
  ;; gtk_tree_model_filter_get_virtual_root not present in GTK 4.0 GIR —
  ;; this entry will produce a warning but is kept for documentation
  ;; (function gtk_tree_model_filter_get_virtual_root (ignore))

  ;; The *_value variants of these accessible methods take parallel arrays of
  ;; enum values and GValues. The C stub generator does not yet support arrays
  ;; of enum values (the macro expansion produces invalid C), so skip them.
  ;; The non-_value variants (update_state, update_relation, update_property)
  ;; are variadic and already skipped via the variadic filter.
  (interface Accessible
    (method update_state_value (ignore))
    (method update_relation_value (ignore))
    (method update_property_value (ignore))
  )

  ;; GIR does not say that these parameters are the length of a string.
  (class Builder
    (constructor new_from_string (parameter length (length_of string)))
    (method add_from_string (parameter length (length_of buffer)))
    (method add_objects_from_string (parameter length (length_of buffer)))
    (method extend_with_template (parameter length (length_of buffer)))
  )
  (class CssProvider
    (method load_from_data (parameter length (length_of data)))
  )
  (interface Editable
    (method insert_text (parameter length (length_of text)))
  )
  (class EntryBuffer
    (constructor new (parameter n_initial_chars (characters_of initial_chars)))
    (method emit_inserted_text (parameter n_chars (characters_of chars)))
    (method insert_text (parameter n_chars (characters_of chars)))
    (method set_text (parameter n_chars (characters_of chars)))
  )
  (class IMContext
    (method set_surrounding (parameter len (length_of text)))
    (method set_surrounding_with_selection (parameter len (length_of text)))
  )
)
