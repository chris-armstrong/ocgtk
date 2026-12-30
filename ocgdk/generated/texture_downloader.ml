(* GENERATED CODE - DO NOT EDIT *)

include Raw.Texture_downloader

let new_ (texture : Texture.texture_t) =
  Raw.Texture_downloader.new_ texture#as_texture

let set_texture self (texture : Texture.texture_t) =
  Raw.Texture_downloader.set_texture self texture#as_texture

let get_texture self =
  new Texture.texture (Raw.Texture_downloader.get_texture self)
