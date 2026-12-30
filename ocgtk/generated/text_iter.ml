(* GENERATED CODE - DO NOT EDIT *)

include Raw.Text_iter

let toggles_tag self (tag : Text_tag.text_tag_t option) =
  Raw.Text_iter.toggles_tag self (Option.map (fun c -> c#as_text_tag) tag)

let starts_tag self (tag : Text_tag.text_tag_t option) =
  Raw.Text_iter.starts_tag self (Option.map (fun c -> c#as_text_tag) tag)

let has_tag self (tag : Text_tag.text_tag_t) =
  Raw.Text_iter.has_tag self tag#as_text_tag

let get_toggled_tags self toggled_on =
  List.map
    (fun ret -> new Text_tag.text_tag ret)
    (Raw.Text_iter.get_toggled_tags self toggled_on)

let get_tags self =
  List.map (fun ret -> new Text_tag.text_tag ret) (Raw.Text_iter.get_tags self)

let get_paintable self =
  Option.map
    (fun ret -> new Ocgdk.Paintable.paintable ret)
    (Raw.Text_iter.get_paintable self)

let get_marks self =
  List.map
    (fun ret -> new Text_mark.text_mark ret)
    (Raw.Text_iter.get_marks self)

let get_child_anchor self =
  Option.map
    (fun ret -> new Text_child_anchor.text_child_anchor ret)
    (Raw.Text_iter.get_child_anchor self)

let get_buffer self =
  new Text_buffer.text_buffer (Raw.Text_iter.get_buffer self)

let forward_to_tag_toggle self (tag : Text_tag.text_tag_t option) =
  Raw.Text_iter.forward_to_tag_toggle self
    (Option.map (fun c -> c#as_text_tag) tag)

let ends_tag self (tag : Text_tag.text_tag_t option) =
  Raw.Text_iter.ends_tag self (Option.map (fun c -> c#as_text_tag) tag)

let backward_to_tag_toggle self (tag : Text_tag.text_tag_t option) =
  Raw.Text_iter.backward_to_tag_toggle self
    (Option.map (fun c -> c#as_text_tag) tag)
