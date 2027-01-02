(overrides
  (library "Pango")

  (enumeration AttrType
    (member font_features (version "1.38"))
    (member foreground_alpha (version "1.38"))
    (member background_alpha (version "1.38"))
    (member allow_breaks (version "1.44"))
    (member show (version "1.44"))
    (member insert_hyphens (version "1.44"))
    (member overline (version "1.46"))
    (member overline_color (version "1.46"))
    (member line_height (version "1.50"))
    (member absolute_line_height (version "1.50"))
    (member word (version "1.50"))
    (member sentence (version "1.50"))
    (member baseline_shift (version "1.50"))
    (member font_scale (version "1.50"))
    (member text_transform (version "1.50"))
  )

  (enumeration BidiType
    (member lri (version "1.48.6"))
    (member rli (version "1.48.6"))
    (member fsi (version "1.48.6"))
    (member pdi (version "1.48.6"))
  )

  (enumeration Script
    (member new_tai_lue (version "1.10"))
    (member buginese (version "1.10"))
    (member glagolitic (version "1.10"))
    (member tifinagh (version "1.10"))
    (member syloti_nagri (version "1.10"))
    (member old_persian (version "1.10"))
    (member kharoshthi (version "1.10"))
    (member unknown (version "1.14"))
    (member balinese (version "1.14"))
    (member cuneiform (version "1.14"))
    (member phoenician (version "1.14"))
    (member phags_pa (version "1.14"))
    (member nko (version "1.14"))
    (member kayah_li (version "1.20.1"))
    (member lepcha (version "1.20.1"))
    (member rejang (version "1.20.1"))
    (member sundanese (version "1.20.1"))
    (member saurashtra (version "1.20.1"))
    (member cham (version "1.20.1"))
    (member ol_chiki (version "1.20.1"))
    (member vai (version "1.20.1"))
    (member carian (version "1.20.1"))
    (member lycian (version "1.20.1"))
    (member lydian (version "1.20.1"))
    (member batak (version "1.32"))
    (member brahmi (version "1.32"))
    (member mandaic (version "1.32"))
    (member chakma (version "1.32"))
    (member meroitic_cursive (version "1.32"))
    (member meroitic_hieroglyphs (version "1.32"))
    (member miao (version "1.32"))
    (member sharada (version "1.32"))
    (member sora_sompeng (version "1.32"))
    (member takri (version "1.32"))
    (member bassa_vah (version "1.40"))
    (member caucasian_albanian (version "1.40"))
    (member duployan (version "1.40"))
    (member elbasan (version "1.40"))
    (member grantha (version "1.40"))
    (member khojki (version "1.40"))
    (member khudawadi (version "1.40"))
    (member linear_a (version "1.40"))
    (member mahajani (version "1.40"))
    (member manichaean (version "1.40"))
    (member mende_kikakui (version "1.40"))
    (member modi (version "1.40"))
    (member mro (version "1.40"))
    (member nabataean (version "1.40"))
    (member old_north_arabian (version "1.40"))
    (member old_permic (version "1.40"))
    (member pahawh_hmong (version "1.40"))
    (member palmyrene (version "1.40"))
    (member pau_cin_hau (version "1.40"))
    (member psalter_pahlavi (version "1.40"))
    (member siddham (version "1.40"))
    (member tirhuta (version "1.40"))
    (member warang_citi (version "1.40"))
    (member ahom (version "1.40"))
    (member anatolian_hieroglyphs (version "1.40"))
    (member hatran (version "1.40"))
    (member multani (version "1.40"))
    (member old_hungarian (version "1.40"))
    (member signwriting (version "1.40"))
  )

  (enumeration TabAlign
    (member right (version "1.50"))
    (member center (version "1.50"))
    (member decimal (version "1.50"))
  )

  (enumeration Variant
    (member all_small_caps (version "1.50"))
    (member petite_caps (version "1.50"))
    (member all_petite_caps (version "1.50"))
    (member unicase (version "1.50"))
    (member title_caps (version "1.50"))
  )

  (enumeration Weight
    (member thin (version "1.24"))
    (member semilight (version "1.36.7"))
    (member book (version "1.24"))
    (member medium (version "1.24"))
    (member ultraheavy (version "1.24"))
  )

  (bitfield FontMask
    (member gravity (version "1.16"))
    (member variations (version "1.42"))
  )

  ;; The two engines are unused and reserved. [extra_attrs] is a list of
  ;; [gpointer] in the GIR, so its elements have no type to convert to.
  (record Analysis
    (field shape_engine (ignore))
    (field lang_engine (ignore))
    (field extra_attrs (ignore))
    (field flags (version "1.16") (default 0))
    (field script (version "1.18") (default 0))
  )

  ;; [attr] is the attribute's base type rather than a value of its own. A copy
  ;; of it would lose the fields after it, and copying that one in turn would
  ;; read past its end.
  (record AttrColor (field attr (ignore)))
  (record AttrFloat (field attr (ignore)))
  (record AttrFontDesc
    (field attr (ignore))
    (field desc (non_null))
  )
  (record AttrFontFeatures
    (field attr (ignore))
    (field features (non_null))
  )
  (record AttrInt (field attr (ignore)))
  (record AttrLanguage (field attr (ignore)))
  ;; The data belongs to the C code that made the shape.
  (record AttrShape
    (field attr (ignore))
    (field data (ignore))
    (field copy_func (ignore))
    (field destroy_func (ignore))
  )
  (record AttrSize (field attr (ignore)))
  (record AttrString
    (field attr (ignore))
    (field value (non_null))
  )

  ;; The copy functions of these four duplicate every string, list and struct
  ;; they point to, and take a reference to the font.
  (record Attribute (ownership deep))
  (record GlyphItem
    (ownership deep)
    (field item (non_null))
    (field glyphs (non_null))
    (field y_offset (version "1.50") (default 0))
    (field start_x_offset (version "1.50") (default 0))
    (field end_x_offset (version "1.50") (default 0))
  )
  (record GlyphString
    (ownership deep)
    (field log_clusters (length num_glyphs) (readonly))
    (method index_to_x (parameter length (length_of text)))
    (method index_to_x_full (parameter length (length_of text)))
    (method x_to_index (parameter length (length_of text)))
  )
  ;; Setting [analysis] would lose the fields of it that OCaml doesn't have.
  (record Item
    (ownership deep)
    (field analysis (readonly))
  )

  ;; It points to a glyph item and a text that the caller has to keep. Nothing
  ;; returns one, so OCaml has no way to get one either.
  (record GlyphItemIter (ignore))

  ;; These keep a pointer to a string that the caller owns. An OCaml string can
  ;; move or be freed while Pango still uses it. [set_family], [set_features],
  ;; [set_variations] and [merge] copy the string.
  (record FontDescription
    (method set_family_static (ignore))
    (method set_features_static (ignore))
    (method set_variations_static (ignore))
    (method merge_static (ignore))
    (method copy_static (ignore))
  )

  (record GlyphVisAttr
    (field is_color (version "1.50") (default false))
  )

  (record LogAttr
    (field is_expandable_space (version "1.18") (default false))
    (field is_word_boundary (version "1.22") (default false))
    (field break_inserts_hyphen (version "1.50") (default false))
    (field break_removes_preceding (version "1.50") (default false))
    (field reserved (ignore))
  )

  ;; GIR does not say that these parameters are the length of a string.
  (class Layout
    (method set_markup (parameter length (length_of markup)))
    (method set_markup_with_accel (parameter length (length_of markup)))
    (method set_text (parameter length (length_of text)))
    (method get_line (borrows_from self))
    (method get_line_readonly (borrows_from self))
    (method get_lines (borrows_from self))
    (method get_lines_readonly (borrows_from self))
  )
  (record LayoutIter
    (method get_line (borrows_from self))
    (method get_line_readonly (borrows_from self))
  )

  ;; The iterator points to the attributes of the list, and [change] and
  ;; [splice] can free those. Copying the list copies its attributes.
  (record AttrList
    (method get_iterator (borrows_from self copy))
  )
  ;; The iterator points into the text, which the collector can move.
  (record ScriptIter
    (constructor new
      (parameter length (length_of text))
      (borrows_from text copy)
    )
  )

  ;; The length counts ranges, and the array has two numbers for each.
  ;; Pango sets [layout] to NULL when it frees the layout, and also when the
  ;; layout changes. The methods that need it either crash then or leave their
  ;; results unset.
  (record LayoutLine
    (ownership deep)
    (method index_to_x (requires layout))
    (method x_to_index (requires layout))
    (method get_x_ranges
      (parameter ranges (elements_per_length 2))
      (requires layout)
    )
    (method get_extents (requires layout))
    (method get_pixel_extents (requires layout))
    (method get_height (requires layout))
  )
)
