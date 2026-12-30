(* GENERATED CODE - DO NOT EDIT *)

include Raw.File_list

let new_from_array (files : Ocgio.File.file_t array) n_files =
  Raw.File_list.new_from_array (Array.map (fun c -> c#as_file) files) n_files

let new_from_list (files : Ocgio.File.file_t list) =
  Raw.File_list.new_from_list (List.map (fun c -> c#as_file) files)

let get_files self =
  List.map (fun ret -> new Ocgio.File.file ret) (Raw.File_list.get_files self)
