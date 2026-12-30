(* GENERATED CODE - DO NOT EDIT *)

(** Holds timing information for a single frame of the application’s displays.

    To retrieve [GdkFrameTimings] objects, use
    {{!Ocgdk.Frame_clock.class-type-frame_clock_t.method-get_timings}[Gdk.FrameClock.get_timings]}
    or
    {{!Ocgdk.Frame_clock.class-type-frame_clock_t.method-get_current_timings}[Gdk.FrameClock.get_current_timings]}.
    The information in [GdkFrameTimings] is useful for precise synchronization
    of video with the event or audio streams, and for measuring quality metrics
    for the application’s display, such as latency and jitter.

    The same type and functions as {!Ocgdk.Raw.Frame_timings}. *)

include module type of struct
  include Raw.Frame_timings
end
