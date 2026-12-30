(* GENERATED CODE - DO NOT EDIT *)
(* LogAttr: LogAttr *)

(** The [PangoLogAttr] structure stores information about the attributes of a
    single character.

    Layer 2 code can use {!Ocpango.Log_attr}, with the same [t]. *)

type t = {
  is_line_break : bool;  (** if set, can break line in front of character *)
  is_mandatory_break : bool;
      (** if set, must break line in front of character *)
  is_char_break : bool;
      (** if set, can break here when doing character wrapping *)
  is_white : bool;  (** is whitespace character *)
  is_cursor_position : bool;
      (** if set, cursor can appear in front of character. i.e. this is a
          grapheme boundary, or the first character in the text. This flag
          implements Unicode's Grapheme Cluster Boundaries semantics. *)
  is_word_start : bool;  (** is first character in a word *)
  is_word_end : bool;
      (** is first non-word char after a word Note that in degenerate cases, you
          could have both [is_word_start] and [is_word_end] set for some
          character. *)
  is_sentence_boundary : bool;
      (** is a sentence boundary. There are two ways to divide sentences. The
          first assigns all inter-sentence whitespace/control/format chars to
          some sentence, so all chars are in some sentence;
          [is_sentence_boundary] denotes the boundaries there. The second way
          doesn't assign between-sentence spaces, etc. to any sentence, so
          [is_sentence_start]/[is_sentence_end] mark the boundaries of those
          sentences. *)
  is_sentence_start : bool;  (** is first character in a sentence *)
  is_sentence_end : bool;
      (** is first char after a sentence. Note that in degenerate cases, you
          could have both [is_sentence_start] and [is_sentence_end] set for some
          character. (e.g. no space after a period, so the next sentence starts
          right away) *)
  backspace_deletes_character : bool;
      (** if set, backspace deletes one character rather than the entire
          grapheme cluster. This field is only meaningful on grapheme boundaries
          (where [is_cursor_position] is set). In some languages, the full
          grapheme (e.g. letter + diacritics) is considered a unit, while in
          others, each decomposed character in the grapheme is a unit. In the
          default implementation of [break], this bit is set on all grapheme
          boundaries except those following Latin, Cyrillic or Greek base
          characters. *)
  is_expandable_space : bool;
      (** is a whitespace character that can possibly be expanded for
          justification purposes. (Since: 1.18)

          Needs Pango 1.18. With an older library it reads as [false], and a
          value you set is ignored. *)
  is_word_boundary : bool;
      (** is a word boundary, as defined by UAX#29. More specifically, means
          that this is not a position in the middle of a word. For example, both
          sides of a punctuation mark are considered word boundaries. This flag
          is particularly useful when selecting text word-by-word. This flag
          implements Unicode's Word Boundaries semantics. (Since: 1.22)

          Needs Pango 1.22. With an older library it reads as [false], and a
          value you set is ignored. *)
  break_inserts_hyphen : bool;
      (** when breaking lines before this char, insert a hyphen. Since: 1.50

          Needs Pango 1.50. With an older library it reads as [false], and a
          value you set is ignored. *)
  break_removes_preceding : bool;
      (** when breaking lines before this char, remove the preceding char. Since
          1.50

          Needs Pango 1.50. With an older library it reads as [false], and a
          value you set is ignored. *)
}

val make :
  is_line_break:bool ->
  is_mandatory_break:bool ->
  is_char_break:bool ->
  is_white:bool ->
  is_cursor_position:bool ->
  is_word_start:bool ->
  is_word_end:bool ->
  is_sentence_boundary:bool ->
  is_sentence_start:bool ->
  is_sentence_end:bool ->
  backspace_deletes_character:bool ->
  ?is_expandable_space:bool ->
  ?is_word_boundary:bool ->
  ?break_inserts_hyphen:bool ->
  ?break_removes_preceding:bool ->
  unit ->
  t
(** A record with these fields. *)

(* Methods *)
