(* GENERATED CODE - DO NOT EDIT *)

include Raw.Css_section

let new_ (file : Ocgio.File.file_t option) start end_ =
  Raw.Css_section.new_ (Option.map (fun c -> c#as_file) file) start end_

let new_with_bytes (file : Ocgio.File.file_t option) bytes start end_ =
  Raw.Css_section.new_with_bytes
    (Option.map (fun c -> c#as_file) file)
    bytes start end_

let get_file self =
  Option.map
    (fun ret -> new Ocgio.File.file ret)
    (Raw.Css_section.get_file self)
