(** C functions for {!Test_list_order}, in a library of their own so that the
    linker reads them before [ocglib], whose [Val_GList] and the like nothing
    else uses. Names that start with [c_] read a list without the converters. *)

module Raw = Ocgtk.Raw
module Layout = Ocpango.Raw.Layout
module Attribute = Ocpango.Raw.Attribute
module Attr_list = Ocpango.Raw.Attr_list
module Glyph_item = Ocpango.Raw.Glyph_item
module Gobject = Ocglib.Gobject

external glist_macro_to_ml : string -> string list = "ml_test_glist_macro_to_ml"

external gslist_macro_to_ml : string -> string list
  = "ml_test_gslist_macro_to_ml"

external glist_function_to_ml : string -> string list
  = "ml_test_glist_function_to_ml"

external gslist_function_to_ml : string -> string list
  = "ml_test_gslist_function_to_ml"

external glist_macro_of_ml : string list -> string = "ml_test_glist_macro_of_ml"

external gslist_macro_of_ml : string list -> string
  = "ml_test_gslist_macro_of_ml"

external glist_function_of_ml : string list -> string
  = "ml_test_glist_function_of_ml"

external gslist_function_of_ml : string list -> string
  = "ml_test_gslist_function_of_ml"

external address : 'a Gobject.obj -> nativeint = "ml_test_address"

external c_size_group_widgets : Raw.Size_group.t -> nativeint array
  = "ml_test_size_group_widgets"

external c_tags : Raw.Text_iter.t -> nativeint array = "ml_test_text_iter_tags"

external c_toggled_tags : Raw.Text_iter.t -> nativeint array
  = "ml_test_text_iter_toggled_tags"

external c_marks : Raw.Text_iter.t -> nativeint array
  = "ml_test_text_iter_marks"

external c_accessibles : Raw.Accessible_list.t -> nativeint array
  = "ml_test_accessible_list_objects"

external c_builder_objects : Raw.Builder.t -> nativeint array
  = "ml_test_builder_objects"

external file_for_path : string -> Ocgio.Raw.File.t = "ml_test_file_for_path"
external attribute_start : Attribute.t -> int = "ml_test_attribute_start"
external attribute_type : Attribute.t -> int = "ml_test_attribute_type"

external c_first_attribute_types : Attr_list.t -> int array
  = "ml_test_first_attribute_types"

external first_glyph_item : Layout.t -> Glyph_item.t
  = "ml_test_first_glyph_item"

external glyph_item_offset : Glyph_item.t -> int = "ml_test_glyph_item_offset"

external c_selected_items : Raw.Icon_view.t -> int array
  = "ml_test_icon_view_selected_items"
