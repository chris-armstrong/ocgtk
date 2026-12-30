(* GENERATED CODE - DO NOT EDIT *)

include Raw.Toplevel_layout

let set_fullscreen self fullscreen (monitor : Monitor.monitor_t option) =
  Raw.Toplevel_layout.set_fullscreen self fullscreen
    (Option.map (fun c -> c#as_monitor) monitor)

let get_fullscreen_monitor self =
  Option.map
    (fun ret -> new Monitor.monitor ret)
    (Raw.Toplevel_layout.get_fullscreen_monitor self)
