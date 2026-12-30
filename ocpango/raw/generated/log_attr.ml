(* GENERATED CODE - DO NOT EDIT *)
(* LogAttr: LogAttr *)

(** The [PangoLogAttr] structure stores information about the attributes of a
    single character.

    Layer 2 code can use {!Ocpango.Log_attr}, with the same [t]. *)

type t = {
  is_line_break : bool;
  is_mandatory_break : bool;
  is_char_break : bool;
  is_white : bool;
  is_cursor_position : bool;
  is_word_start : bool;
  is_word_end : bool;
  is_sentence_boundary : bool;
  is_sentence_start : bool;
  is_sentence_end : bool;
  backspace_deletes_character : bool;
  is_expandable_space : bool;
  is_word_boundary : bool;
  break_inserts_hyphen : bool;
  break_removes_preceding : bool;
}

let make ~is_line_break ~is_mandatory_break ~is_char_break ~is_white
    ~is_cursor_position ~is_word_start ~is_word_end ~is_sentence_boundary
    ~is_sentence_start ~is_sentence_end ~backspace_deletes_character
    ?(is_expandable_space = false) ?(is_word_boundary = false)
    ?(break_inserts_hyphen = false) ?(break_removes_preceding = false) () =
  {
    is_line_break;
    is_mandatory_break;
    is_char_break;
    is_white;
    is_cursor_position;
    is_word_start;
    is_word_end;
    is_sentence_boundary;
    is_sentence_start;
    is_sentence_end;
    backspace_deletes_character;
    is_expandable_space;
    is_word_boundary;
    break_inserts_hyphen;
    break_removes_preceding;
  }

(* Methods *)
