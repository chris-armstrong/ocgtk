(* GENERATED CODE - DO NOT EDIT *)

include Raw.Css_section

let new_ (file : Ocgio.File.file_t option) start end_ =
  Raw.Css_section.new_ (Option.map (fun o -> o#as_file) file) start end_

let new_with_bytes (file : Ocgio.File.file_t option) bytes start end_ =
  Raw.Css_section.new_with_bytes
    (Option.map (fun o -> o#as_file) file)
    bytes start end_

let get_file self =
  Option.map (new Ocgio.File.file) (Raw.Css_section.get_file self)
