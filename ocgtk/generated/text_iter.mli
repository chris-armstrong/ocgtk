(* GENERATED CODE - DO NOT EDIT *)

(** Iterates over the contents of a [GtkTextBuffer].

    You may wish to begin by reading the text widget conceptual overview, which
    gives an overview of all the objects and data types related to the text
    widget and how they work together.

    The same type and functions as {!Ocgtk.Raw.Text_iter}, except that objects
    are passed and returned as layer 2 objects. *)

type t = Raw.Text_iter.t

external gtype : unit -> Gobject.Type.t = "ml_gtk_text_iter_get_type"

val toggles_tag : t -> Text_tag.text_tag_t option -> bool
(** Gets whether a range with [tag] applied to it begins or ends at [iter].

    This is equivalent to
    ({{!Ocgtk.Text_iter.val-starts_tag}[gtk_text_iter_starts_tag ()]} ||
    {{!Ocgtk.Text_iter.val-ends_tag}[gtk_text_iter_ends_tag ()]}) *)

external starts_word : t -> bool = "ml_gtk_text_iter_starts_word"
(** Determines whether [iter] begins a natural-language word.

    Word breaks are determined by Pango and should be correct for nearly any
    language. *)

val starts_tag : t -> Text_tag.text_tag_t option -> bool
(** Returns [true] if [tag] is toggled on at exactly this point.

    If [tag] is [None], returns [true] if any tag is toggled on at this point.

    Note that if this function returns [true], it means that [iter] is at the
    beginning of the tagged range, and that the character at [iter] is inside
    the tagged range. In other words, unlike
    {{!Ocgtk.Text_iter.val-ends_tag}[Gtk.TextIter.ends_tag]}, if this function
    returns [true], {{!Ocgtk.Text_iter.val-has_tag}[Gtk.TextIter.has_tag]} will
    also return [true] for the same parameters. *)

external starts_sentence : t -> bool = "ml_gtk_text_iter_starts_sentence"
(** Determines whether [iter] begins a sentence.

    Sentence boundaries are determined by Pango and should be correct for nearly
    any language. *)

external starts_line : t -> bool = "ml_gtk_text_iter_starts_line"
(** Returns [true] if [iter] begins a paragraph.

    This is the case if
    {{!Ocgtk.Text_iter.val-get_line_offset}[Gtk.TextIter.get_line_offset]} would
    return 0. However this function is potentially more efficient than
    {{!Ocgtk.Text_iter.val-get_line_offset}[Gtk.TextIter.get_line_offset]},
    because it doesn’t have to compute the offset, it just has to see whether
    it’s 0. *)

external set_visible_line_offset : t -> int -> unit
  = "ml_gtk_text_iter_set_visible_line_offset"
(** Like {{!Ocgtk.Text_iter.val-set_line_offset}[Gtk.TextIter.set_line_offset]},
    but the offset is in visible characters, i.e. text with a tag making it
    invisible is not counted in the offset. *)

external set_visible_line_index : t -> int -> unit
  = "ml_gtk_text_iter_set_visible_line_index"
(** Like {{!Ocgtk.Text_iter.val-set_line_index}[Gtk.TextIter.set_line_index]},
    but the index is in visible bytes, i.e. text with a tag making it invisible
    is not counted in the index. *)

external set_offset : t -> int -> unit = "ml_gtk_text_iter_set_offset"
(** Sets [iter] to point to [char_offset].

    [char_offset] counts from the start of the entire text buffer, starting with
    0. *)

external set_line_offset : t -> int -> unit = "ml_gtk_text_iter_set_line_offset"
(** Moves [iter] within a line, to a new character (not byte) offset.

    The given character offset must be less than or equal to the number of
    characters in the line; if equal, [iter] moves to the start of the next
    line. See
    {{!Ocgtk.Text_iter.val-set_line_index}[Gtk.TextIter.set_line_index]} if you
    have a byte index rather than a character offset. *)

external set_line_index : t -> int -> unit = "ml_gtk_text_iter_set_line_index"
(** Same as
    {{!Ocgtk.Text_iter.val-set_line_offset}[Gtk.TextIter.set_line_offset]}, but
    works with a byte index. The given byte index must be at the start of a
    character, it can’t be in the middle of a UTF-8 encoded character. *)

external set_line : t -> int -> unit = "ml_gtk_text_iter_set_line"
(** Moves iterator [iter] to the start of the line [line_number].

    If [line_number] is negative or larger than or equal to the number of lines
    in the buffer, moves [iter] to the start of the last line in the buffer. *)

external order : t -> t -> unit = "ml_gtk_text_iter_order"
(** Swaps the value of [first] and [second] if [second] comes before [first] in
    the buffer.

    That is, ensures that [first] and [second] are in sequence. Most text buffer
    functions that take a range call this automatically on your behalf, so
    there’s no real reason to call it yourself in those cases. There are some
    exceptions, such as
    {{!Ocgtk.Text_iter.val-in_range}[Gtk.TextIter.in_range]}, that expect a
    pre-sorted range. *)

external is_start : t -> bool = "ml_gtk_text_iter_is_start"
(** Returns [true] if [iter] is the first iterator in the buffer. *)

external is_end : t -> bool = "ml_gtk_text_iter_is_end"
(** Returns [true] if [iter] is the end iterator.

    This means it is one past the last dereferenceable iterator in the buffer.
    {{!Ocgtk.Text_iter.val-is_end}[Gtk.TextIter.is_end]} is the most efficient
    way to check whether an iterator is the end iterator. *)

external is_cursor_position : t -> bool = "ml_gtk_text_iter_is_cursor_position"
(** Determine if [iter] is at a cursor position.

    See
    {{!Ocgtk.Text_iter.val-forward_cursor_position}[Gtk.TextIter.forward_cursor_position]}
    or {{!Ocpango.Log_attr}[Pango.LogAttr]} or [Pango.break] for details on what
    a cursor position is. *)

external inside_word : t -> bool = "ml_gtk_text_iter_inside_word"
(** Determines whether the character pointed by [iter] is part of a
    natural-language word (as opposed to say inside some whitespace).

    Word breaks are determined by Pango and should be correct for nearly any
    language.

    Note that if {{!Ocgtk.Text_iter.val-starts_word}[Gtk.TextIter.starts_word]}
    returns [true], then this function returns [true] too, since [iter] points
    to the first character of the word. *)

external inside_sentence : t -> bool = "ml_gtk_text_iter_inside_sentence"
(** Determines whether [iter] is inside a sentence (as opposed to in between two
    sentences, e.g. after a period and before the first letter of the next
    sentence).

    Sentence boundaries are determined by Pango and should be correct for nearly
    any language. *)

external in_range : t -> t -> t -> bool = "ml_gtk_text_iter_in_range"
(** Checks whether [iter] falls in the range \[[start], [end]).

    [start] and [end] must be in ascending order. *)

val has_tag : t -> Text_tag.text_tag_t -> bool
(** Returns [true] if [iter] points to a character that is part of a range
    tagged with [tag].

    See also {{!Ocgtk.Text_iter.val-starts_tag}[Gtk.TextIter.starts_tag]} and
    {{!Ocgtk.Text_iter.val-ends_tag}[Gtk.TextIter.ends_tag]}. *)

external get_visible_text : t -> t -> string
  = "ml_gtk_text_iter_get_visible_text"
(** Returns visible text in the given range.

    Like {{!Ocgtk.Text_iter.val-get_text}[Gtk.TextIter.get_text]}, but invisible
    text is not included. Invisible text is usually invisible because a
    [GtkTextTag] with the “invisible” attribute turned on has been applied to
    it. *)

external get_visible_slice : t -> t -> string
  = "ml_gtk_text_iter_get_visible_slice"
(** Returns visible text in the given range.

    Like {{!Ocgtk.Text_iter.val-get_slice}[Gtk.TextIter.get_slice]}, but
    invisible text is not included. Invisible text is usually invisible because
    a [GtkTextTag] with the “invisible” attribute turned on has been applied to
    it. *)

external get_visible_line_offset : t -> int
  = "ml_gtk_text_iter_get_visible_line_offset"
(** Returns the offset in characters from the start of the line to the given
    [iter], not counting characters that are invisible due to tags with the
    “invisible” flag toggled on. *)

external get_visible_line_index : t -> int
  = "ml_gtk_text_iter_get_visible_line_index"
(** Returns the number of bytes from the start of the line to the given [iter],
    not counting bytes that are invisible due to tags with the “invisible” flag
    toggled on. *)

val get_toggled_tags : t -> bool -> Text_tag.text_tag_t list
(** Returns a list of [GtkTextTag] that are toggled on or off at this point.

    If [toggled_on] is [true], the list contains tags that are toggled on. If a
    tag is toggled on at [iter], then some non-empty range of characters
    following [iter] has that tag applied to it. If a tag is toggled off, then
    some non-empty range following [iter] does not have the tag applied to it.
*)

external get_text : t -> t -> string = "ml_gtk_text_iter_get_text"
(** Returns text in the given range.

    If the range contains non-text elements such as images, the character and
    byte offsets in the returned string will not correspond to character and
    byte offsets in the buffer. If you want offsets to correspond, see
    {{!Ocgtk.Text_iter.val-get_slice}[Gtk.TextIter.get_slice]}. *)

val get_tags : t -> Text_tag.text_tag_t list
(** Returns a list of tags that apply to [iter], in ascending order of priority.

    The highest-priority tags are last.

    The [GtkTextTag]s in the list don’t have a reference added, but you have to
    free the list itself. *)

external get_slice : t -> t -> string = "ml_gtk_text_iter_get_slice"
(** Returns the text in the given range.

    A “slice” is an array of characters encoded in UTF-8 format, including the
    Unicode “unknown” character 0xFFFC for iterable non-character elements in
    the buffer, such as images. Because images are encoded in the slice, byte
    and character offsets in the returned array will correspond to byte offsets
    in the text buffer. Note that 0xFFFC can occur in normal text as well, so it
    is not a reliable indicator that a paintable or widget is in the buffer. *)

val get_paintable : t -> Ocgdk.Paintable.paintable_t option
(** If the element at [iter] is a paintable, the paintable is returned.

    Otherwise, [None] is returned. *)

external get_offset : t -> int = "ml_gtk_text_iter_get_offset"
(** Returns the character offset of an iterator.

    Each character in a [GtkTextBuffer] has an offset, starting with 0 for the
    first character in the buffer. Use [Gtk.TextBuffer.get_iter_at_offset] to
    convert an offset back into an iterator. *)

val get_marks : t -> Text_mark.text_mark_t list
[@@ocaml.doc
  "Returns a list of all [GtkTextMark] at this location.\n\n\
   Because marks are not iterable (they don’t take up any \"space\"\n\
   in the buffer, they are just marks in between iterable locations),\n\
   multiple marks can exist in the same place.\n\n\
   The returned list is not in any meaningful order."]

external get_line_offset : t -> int = "ml_gtk_text_iter_get_line_offset"
(** Returns the character offset of the iterator, counting from the start of a
    newline-terminated line.

    The first character on the line has offset 0. *)

external get_line_index : t -> int = "ml_gtk_text_iter_get_line_index"
(** Returns the byte index of the iterator, counting from the start of a
    newline-terminated line.

    Remember that [GtkTextBuffer] encodes text in UTF-8, and that characters can
    require a variable number of bytes to represent. *)

external get_line : t -> int = "ml_gtk_text_iter_get_line"
(** Returns the line number containing the iterator.

    Lines in a [GtkTextBuffer] are numbered beginning with 0 for the first line
    in the buffer. *)

external get_language : t -> Ocpango.Raw.Language.t
  = "ml_gtk_text_iter_get_language"
(** Returns the language in effect at [iter].

    If no tags affecting language apply to [iter], the return value is identical
    to that of [Gtk.get_default_language]. *)

val get_child_anchor : t -> Text_child_anchor.text_child_anchor_t option
(** If the location at [iter] contains a child anchor, the anchor is returned.

    Otherwise, [None] is returned. *)

external get_chars_in_line : t -> int = "ml_gtk_text_iter_get_chars_in_line"
(** Returns the number of characters in the line containing [iter], including
    the paragraph delimiters. *)

external get_char : t -> int = "ml_gtk_text_iter_get_char"
(** The Unicode character at this iterator is returned.

    Equivalent to operator* on a C++ iterator. If the element at this iterator
    is a non-character element, such as an image embedded in the buffer, the
    Unicode “unknown” character 0xFFFC is returned. If invoked on the end
    iterator, zero is returned; zero is not a valid Unicode character.

    So you can write a loop which ends when this function returns 0. *)

external get_bytes_in_line : t -> int = "ml_gtk_text_iter_get_bytes_in_line"
(** Returns the number of bytes in the line containing [iter], including the
    paragraph delimiters. *)

val get_buffer : t -> Text_buffer.text_buffer_t
(** Returns the [GtkTextBuffer] this iterator is associated with. *)

external forward_word_ends : t -> int -> bool
  = "ml_gtk_text_iter_forward_word_ends"
(** Calls
    {{!Ocgtk.Text_iter.val-forward_word_end}[Gtk.TextIter.forward_word_end]} up
    to [count] times. *)

external forward_word_end : t -> bool = "ml_gtk_text_iter_forward_word_end"
(** Moves forward to the next word end.

    If [iter] is currently on a word end, moves forward to the next one after
    that.

    Word breaks are determined by Pango and should be correct for nearly any
    language. *)

external forward_visible_word_ends : t -> int -> bool
  = "ml_gtk_text_iter_forward_visible_word_ends"
(** Calls
    {{!Ocgtk.Text_iter.val-forward_visible_word_end}[Gtk.TextIter.forward_visible_word_end]}
    up to [count] times. *)

external forward_visible_word_end : t -> bool
  = "ml_gtk_text_iter_forward_visible_word_end"
(** Moves forward to the next visible word end.

    If [iter] is currently on a word end, moves forward to the next one after
    that.

    Word breaks are determined by Pango and should be correct for nearly any
    language *)

external forward_visible_lines : t -> int -> bool
  = "ml_gtk_text_iter_forward_visible_lines"
(** Moves [count] visible lines forward, if possible.

    If [count] would move past the start or end of the buffer, moves to the
    start or end of the buffer.

    The return value indicates whether the iterator moved onto a dereferenceable
    position; if the iterator didn’t move, or moved onto the end iterator, then
    [false] is returned. If [count] is 0, the function does nothing and returns
    [false]. If [count] is negative, moves backward by 0 - [count] lines. *)

external forward_visible_line : t -> bool
  = "ml_gtk_text_iter_forward_visible_line"
(** Moves [iter] to the start of the next visible line.

    Returns [true] if there was a next line to move to, and [false] if [iter]
    was simply moved to the end of the buffer and is now not dereferenceable, or
    if [iter] was already at the end of the buffer. *)

external forward_visible_cursor_positions : t -> int -> bool
  = "ml_gtk_text_iter_forward_visible_cursor_positions"
(** Moves up to [count] visible cursor positions.

    See
    {{!Ocgtk.Text_iter.val-forward_cursor_position}[Gtk.TextIter.forward_cursor_position]}
    for details. *)

external forward_visible_cursor_position : t -> bool
  = "ml_gtk_text_iter_forward_visible_cursor_position"
(** Moves [iter] forward to the next visible cursor position.

    See
    {{!Ocgtk.Text_iter.val-forward_cursor_position}[Gtk.TextIter.forward_cursor_position]}
    for details. *)

val forward_to_tag_toggle : t -> Text_tag.text_tag_t option -> bool
(** Moves forward to the next toggle (on or off) of the [tag], or to the next
    toggle of any tag if [tag] is [None].

    If no matching tag toggles are found, returns [false], otherwise [true].
    Does not return toggles located at [iter], only toggles after [iter]. Sets
    [iter] to the location of the toggle, or to the end of the buffer if no
    toggle is found. *)

external forward_to_line_end : t -> bool
  = "ml_gtk_text_iter_forward_to_line_end"
(** Moves the iterator to point to the paragraph delimiter characters.

    The possible characters are either a newline, a carriage return, a carriage
    return/newline in sequence, or the Unicode paragraph separator character.

    If the iterator is already at the paragraph delimiter characters, moves to
    the paragraph delimiter characters for the next line. If [iter] is on the
    last line in the buffer, which does not end in paragraph delimiters, moves
    to the end iterator (end of the last line), and returns [false]. *)

external forward_to_end : t -> unit = "ml_gtk_text_iter_forward_to_end"
(** Moves [iter] forward to the “end iterator”, which points one past the last
    valid character in the buffer.

    {{!Ocgtk.Text_iter.val-get_char}[Gtk.TextIter.get_char]} called on the end
    iterator returns 0, which is convenient for writing loops. *)

external forward_sentence_ends : t -> int -> bool
  = "ml_gtk_text_iter_forward_sentence_ends"
(** Calls
    {{!Ocgtk.Text_iter.val-forward_sentence_end}[Gtk.TextIter.forward_sentence_end]}
    [count] times.

    If [count] is negative, moves backward instead of forward. *)

external forward_sentence_end : t -> bool
  = "ml_gtk_text_iter_forward_sentence_end"
(** Moves forward to the next sentence end.

    If [iter] is at the end of a sentence, moves to the next end of sentence.

    Sentence boundaries are determined by Pango and should be correct for nearly
    any language. *)

external forward_search :
  t -> string -> Enums.textsearchflags -> t option -> bool * t * t
  = "ml_gtk_text_iter_forward_search"
(** Searches forward for [str].

    Any match is returned by setting [match_start] to the first character of the
    match and [match_end] to the first character after the match. The search
    will not continue past [limit]. Note that a search is a linear or O(n)
    operation, so you may wish to use [limit] to avoid locking up your UI on
    large buffers.

    [match_start] will never be set to a [GtkTextIter] located before [iter],
    even if there is a possible [match_end] after or at [iter]. *)

external forward_lines : t -> int -> bool = "ml_gtk_text_iter_forward_lines"
(** Moves [count] lines forward, if possible.

    If [count] would move past the start or end of the buffer, moves to the
    start or end of the buffer.

    The return value indicates whether the iterator moved onto a dereferenceable
    position; if the iterator didn’t move, or moved onto the end iterator, then
    [false] is returned. If [count] is 0, the function does nothing and returns
    [false]. If [count] is negative, moves backward by 0 - [count] lines. *)

external forward_line : t -> bool = "ml_gtk_text_iter_forward_line"
(** Moves [iter] to the start of the next line.

    If the iter is already on the last line of the buffer, moves the iter to the
    end of the current line. If after the operation, the iter is at the end of
    the buffer and not dereferenceable, returns [false]. Otherwise, returns
    [true]. *)

external forward_cursor_positions : t -> int -> bool
  = "ml_gtk_text_iter_forward_cursor_positions"
(** Moves up to [count] cursor positions.

    See
    {{!Ocgtk.Text_iter.val-forward_cursor_position}[Gtk.TextIter.forward_cursor_position]}
    for details. *)

external forward_cursor_position : t -> bool
  = "ml_gtk_text_iter_forward_cursor_position"
[@@ocaml.doc
  "Moves [iter] forward by a single cursor position.\n\n\
   Cursor positions are (unsurprisingly) positions where the\n\
   cursor can appear. Perhaps surprisingly, there may not be\n\
   a cursor position between all characters. The most common\n\
   example for European languages would be a carriage return/newline\n\
   sequence.\n\n\
   For some Unicode characters, the equivalent of say the letter “a”\n\
   with an accent mark will be represented as two characters, first\n\
   the letter then a \"combining mark\" that causes the accent to be\n\
   rendered; so the cursor can’t go between those two characters.\n\n\
   See also the {{!Ocpango.Log_attr}[Pango.LogAttr]} struct and the \
   [Pango.break]\n\
   function."]

external forward_chars : t -> int -> bool = "ml_gtk_text_iter_forward_chars"
(** Moves [count] characters if possible.

    If [count] would move past the start or end of the buffer, moves to the
    start or end of the buffer.

    The return value indicates whether the new position of [iter] is different
    from its original position, and dereferenceable (the last iterator in the
    buffer is not dereferenceable). If [count] is 0, the function does nothing
    and returns [false]. *)

external forward_char : t -> bool = "ml_gtk_text_iter_forward_char"
(** Moves [iter] forward by one character offset.

    Note that images embedded in the buffer occupy 1 character slot, so this
    function may actually move onto an image instead of a character, if you have
    images in your buffer. If [iter] is the end iterator or one character before
    it, [iter] will now point at the end iterator, and this function returns
    [false] for convenience when writing loops. *)

external equal : t -> t -> bool = "ml_gtk_text_iter_equal"
(** Tests whether two iterators are equal, using the fastest possible mechanism.

    This function is very fast; you can expect it to perform better than e.g.
    getting the character offset for each iterator and comparing the offsets
    yourself. Also, it’s a bit faster than
    {{!Ocgtk.Text_iter.val-compare}[Gtk.TextIter.compare]}. *)

external ends_word : t -> bool = "ml_gtk_text_iter_ends_word"
(** Determines whether [iter] ends a natural-language word.

    Word breaks are determined by Pango and should be correct for nearly any
    language. *)

val ends_tag : t -> Text_tag.text_tag_t option -> bool
(** Returns [true] if [tag] is toggled off at exactly this point.

    If [tag] is [None], returns [true] if any tag is toggled off at this point.

    Note that if this function returns [true], it means that [iter] is at the
    end of the tagged range, but that the character at [iter] is outside the
    tagged range. In other words, unlike
    {{!Ocgtk.Text_iter.val-starts_tag}[Gtk.TextIter.starts_tag]}, if this
    function returns [true],
    {{!Ocgtk.Text_iter.val-has_tag}[Gtk.TextIter.has_tag]} will return [false]
    for the same parameters. *)

external ends_sentence : t -> bool = "ml_gtk_text_iter_ends_sentence"
(** Determines whether [iter] ends a sentence.

    Sentence boundaries are determined by Pango and should be correct for nearly
    any language. *)

external ends_line : t -> bool = "ml_gtk_text_iter_ends_line"
(** Returns [true] if [iter] points to the start of the paragraph delimiter
    characters for a line.

    Delimiters will be either a newline, a carriage return, a carriage return
    followed by a newline, or a Unicode paragraph separator character.

    Note that an iterator pointing to the \n of a \r\n pair will not be counted
    as the end of a line, the line ends before the \r. The end iterator is
    considered to be at the end of a line, even though there are no paragraph
    delimiter chars there. *)

external editable : t -> bool -> bool = "ml_gtk_text_iter_editable"
(** Returns whether the character at [iter] is within an editable region of
    text.

    Non-editable text is “locked” and can’t be changed by the user via
    [GtkTextView]. If no tags applied to this text affect editability,
    [default_setting] will be returned.

    You don’t want to use this function to decide whether text can be inserted
    at [iter], because for insertion you don’t want to know whether the char at
    [iter] is inside an editable range, you want to know whether a new character
    inserted at [iter] would be inside an editable range. Use
    {{!Ocgtk.Text_iter.val-can_insert}[Gtk.TextIter.can_insert]} to handle this
    case. *)

external compare : t -> t -> int = "ml_gtk_text_iter_compare"
(** A qsort()-style function that returns negative if [lhs] is less than [rhs],
    positive if [lhs] is greater than [rhs], and 0 if they’re equal.

    Ordering is in character offset order, i.e. the first character in the
    buffer is less than the second character in the buffer. *)

external can_insert : t -> bool -> bool = "ml_gtk_text_iter_can_insert"
(** Considering the default editability of the buffer, and tags that affect
    editability, determines whether text inserted at [iter] would be editable.

    If text inserted at [iter] would be editable then the user should be allowed
    to insert text at [iter].
    {{!Ocgtk.Text_buffer.class-type-text_buffer_t.method-insert_interactive}[Gtk.TextBuffer.insert_interactive]}
    uses this function to decide whether insertions are allowed at a given
    position. *)

external backward_word_starts : t -> int -> bool
  = "ml_gtk_text_iter_backward_word_starts"
(** Calls
    {{!Ocgtk.Text_iter.val-backward_word_start}[Gtk.TextIter.backward_word_start]}
    up to [count] times. *)

external backward_word_start : t -> bool
  = "ml_gtk_text_iter_backward_word_start"
(** Moves backward to the previous word start.

    If [iter] is currently on a word start, moves backward to the next one after
    that.

    Word breaks are determined by Pango and should be correct for nearly any
    language *)

external backward_visible_word_starts : t -> int -> bool
  = "ml_gtk_text_iter_backward_visible_word_starts"
(** Calls
    {{!Ocgtk.Text_iter.val-backward_visible_word_start}[Gtk.TextIter.backward_visible_word_start]}
    up to [count] times. *)

external backward_visible_word_start : t -> bool
  = "ml_gtk_text_iter_backward_visible_word_start"
(** Moves backward to the previous visible word start.

    If [iter] is currently on a word start, moves backward to the next one after
    that.

    Word breaks are determined by Pango and should be correct for nearly any
    language. *)

external backward_visible_lines : t -> int -> bool
  = "ml_gtk_text_iter_backward_visible_lines"
(** Moves [count] visible lines backward, if possible.

    If [count] would move past the start or end of the buffer, moves to the
    start or end of the buffer.

    The return value indicates whether the iterator moved onto a dereferenceable
    position; if the iterator didn’t move, or moved onto the end iterator, then
    [false] is returned. If [count] is 0, the function does nothing and returns
    [false]. If [count] is negative, moves forward by 0 - [count] lines. *)

external backward_visible_line : t -> bool
  = "ml_gtk_text_iter_backward_visible_line"
(** Moves [iter] to the start of the previous visible line.

    Returns [true] if [iter] could be moved; i.e. if [iter] was at character
    offset 0, this function returns [false]. Therefore if [iter] was already on
    line 0, but not at the start of the line, [iter] is snapped to the start of
    the line and the function returns [true]. (Note that this implies that in a
    loop calling this function, the line number may not change on every
    iteration, if your first iteration is on line 0.) *)

external backward_visible_cursor_positions : t -> int -> bool
  = "ml_gtk_text_iter_backward_visible_cursor_positions"
(** Moves up to [count] visible cursor positions.

    See
    {{!Ocgtk.Text_iter.val-backward_cursor_position}[Gtk.TextIter.backward_cursor_position]}
    for details. *)

external backward_visible_cursor_position : t -> bool
  = "ml_gtk_text_iter_backward_visible_cursor_position"
(** Moves [iter] backward to the previous visible cursor position.

    See
    {{!Ocgtk.Text_iter.val-backward_cursor_position}[Gtk.TextIter.backward_cursor_position]}
    for details. *)

val backward_to_tag_toggle : t -> Text_tag.text_tag_t option -> bool
(** Moves backward to the next toggle (on or off) of the [tag], or to the next
    toggle of any tag if [tag] is [None].

    If no matching tag toggles are found, returns [false], otherwise [true].
    Does not return toggles located at [iter], only toggles before [iter]. Sets
    [iter] to the location of the toggle, or the start of the buffer if no
    toggle is found. *)

external backward_sentence_starts : t -> int -> bool
  = "ml_gtk_text_iter_backward_sentence_starts"
(** Calls
    {{!Ocgtk.Text_iter.val-backward_sentence_start}[Gtk.TextIter.backward_sentence_start]}
    up to [count] times.

    If [count] is negative, moves forward instead of backward. *)

external backward_sentence_start : t -> bool
  = "ml_gtk_text_iter_backward_sentence_start"
(** Moves backward to the previous sentence start.

    If [iter] is already at the start of a sentence, moves backward to the next
    one.

    Sentence boundaries are determined by Pango and should be correct for nearly
    any language. *)

external backward_search :
  t -> string -> Enums.textsearchflags -> t option -> bool * t * t
  = "ml_gtk_text_iter_backward_search"
(** Same as
    {{!Ocgtk.Text_iter.val-forward_search}[Gtk.TextIter.forward_search]}, but
    moves backward.

    [match_end] will never be set to a [GtkTextIter] located after [iter], even
    if there is a possible [match_start] before or at [iter]. *)

external backward_lines : t -> int -> bool = "ml_gtk_text_iter_backward_lines"
(** Moves [count] lines backward, if possible.

    If [count] would move past the start or end of the buffer, moves to the
    start or end of the buffer.

    The return value indicates whether the iterator moved onto a dereferenceable
    position; if the iterator didn’t move, or moved onto the end iterator, then
    [false] is returned. If [count] is 0, the function does nothing and returns
    [false]. If [count] is negative, moves forward by 0 - [count] lines. *)

external backward_line : t -> bool = "ml_gtk_text_iter_backward_line"
(** Moves [iter] to the start of the previous line.

    Returns [true] if [iter] could be moved; i.e. if [iter] was at character
    offset 0, this function returns [false]. Therefore, if [iter] was already on
    line 0, but not at the start of the line, [iter] is snapped to the start of
    the line and the function returns [true]. (Note that this implies that in a
    loop calling this function, the line number may not change on every
    iteration, if your first iteration is on line 0.) *)

external backward_cursor_positions : t -> int -> bool
  = "ml_gtk_text_iter_backward_cursor_positions"
(** Moves up to [count] cursor positions.

    See
    {{!Ocgtk.Text_iter.val-forward_cursor_position}[Gtk.TextIter.forward_cursor_position]}
    for details. *)

external backward_cursor_position : t -> bool
  = "ml_gtk_text_iter_backward_cursor_position"
(** Like
    {{!Ocgtk.Text_iter.val-forward_cursor_position}[Gtk.TextIter.forward_cursor_position]},
    but moves backward. *)

external backward_chars : t -> int -> bool = "ml_gtk_text_iter_backward_chars"
(** Moves [count] characters backward, if possible.

    If [count] would move past the start or end of the buffer, moves to the
    start or end of the buffer.

    The return value indicates whether the iterator moved onto a dereferenceable
    position; if the iterator didn’t move, or moved onto the end iterator, then
    [false] is returned. If [count] is 0, the function does nothing and returns
    [false]. *)

external backward_char : t -> bool = "ml_gtk_text_iter_backward_char"
(** Moves backward by one character offset.

    Returns [true] if movement was possible; if [iter] was the first in the
    buffer (character offset 0), this function returns [false] for convenience
    when writing loops. *)

external assign : t -> t -> unit = "ml_gtk_text_iter_assign"
(** Assigns the value of [other] to [iter].

    This function is not useful in applications, because iterators can be
    assigned with [GtkTextIter i = j;].

    The function is used by language bindings. *)

external copy : t -> t = "ml_gtk_text_iter_field_copy"
(** A new record with the same contents. Changing it doesn't change the
    original. *)
