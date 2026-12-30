(** C functions for {!Test_pointer_records}, in a library of their own so that
    the linker reads them before the binding's stubs. Nothing else needs the
    converters of [PangoAnalysis], so it would leave those out. *)

module Recent_data = Ocgtk.Raw.Recent_data
module Attribute = Ocpango.Raw.Attribute
module Analysis = Ocpango.Raw.Analysis
module Language = Ocpango.Raw.Language
module Font_description = Ocpango.Raw.Font_description

external round_trip : Recent_data.t -> Recent_data.t
  = "ml_test_recent_data_round_trip"

external all_null : unit -> Recent_data.t = "ml_test_recent_data_all_null"

external analysis_round_trip : Analysis.t -> Analysis.t
  = "ml_test_analysis_round_trip"

external font_description : string -> Font_description.t
  = "ml_test_font_description"

external language : string -> Language.t = "ml_test_language"
external attribute : string -> Attribute.t = "ml_test_attribute"

external can_convert_attributes : unit -> bool
  = "ml_test_pango_can_convert_attributes"

external shape_attribute : unit -> Attribute.t = "ml_test_shape_attribute"
