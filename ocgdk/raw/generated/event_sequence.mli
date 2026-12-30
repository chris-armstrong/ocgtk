(* GENERATED CODE - DO NOT EDIT *)
(* EventSequence: EventSequence *)

(** An opaque type representing a sequence of related events.

    Layer 2 code can use {!Ocgdk.Event_sequence}, with the same [t]. *)

type t = [ `gdk_event_sequence ] Gobject.record

external gtype : unit -> Gobject.Type.t = "ml_gdk_event_sequence_get_type"

(* Methods *)
