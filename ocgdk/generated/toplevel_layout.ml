(* GENERATED CODE - DO NOT EDIT *)

include Raw.Toplevel_layout

let set_fullscreen self fullscreen (monitor : Monitor.monitor_t option) =
  Raw.Toplevel_layout.set_fullscreen self fullscreen
    (Option.map (fun o -> o#as_monitor) monitor)

let get_fullscreen_monitor self =
  Option.map
    (new Monitor.monitor)
    (Raw.Toplevel_layout.get_fullscreen_monitor self)
