(**************************************************************************)
(*                ocgtk - OCaml bindings for GTK4                         *)
(*                                                                        *)
(*    This program is free software; you can redistribute it              *)
(*    and/or modify it under the terms of the GNU Library General         *)
(*    Public License version 2, as published by the                       *)
(*    Free Software Foundation with the exception described in file       *)
(*    COPYING which comes with the library.                               *)
(*                                                                        *)
(*    Based on lablgtk3 (https://github.com/garrigue/lablgtk)             *)
(*                                                                        *)
(**************************************************************************)

(** Interface to GLib functions (GTK4 / GLib 2.66+)

    This module provides access to GLib functionality used by GTK4:
    - Main event loop
    - Timeout and idle callbacks
    - Character set conversion (UTF-8)
    - String utilities *)

type unichar = int
(** Unicode character (UTF-32 code point) *)

type unistring = unichar array
(** Array of Unicode characters *)

exception GError of string
(** Exception raised for GLib errors *)

(** {2 Main Event Loop} *)

(** The GLib main loop.

    All loops created here run on GLib's default main context. That is the same
    context that [Ocgtk.Main] and [Ocgtk.Application] run, so timeouts, idle
    callbacks and signal handlers are dispatched whichever of them is running
    the loop.

    For a GTK program you normally don't need this module.
    [Ocgtk.Application#run] (or [Ocgtk.Main.main] without an application) runs
    the loop for you. Use [Main] when you need a loop of your own, for example a
    nested loop that waits for something while keeping the UI responsive:

    {[
    let wait_until (ready : bool ref) =
      let loop = Glib.Main.create false in
      let _ =
        Glib.Timeout.add ~ms:100
          ~callback:(fun () ->
            if !ready then (
              Glib.Main.quit loop;
              false)
            else true)
          ()
      in
      Glib.Main.run loop
    ]}

    This module doesn't initialise GTK. Inside a [Ocgtk.Application] that has
    already happened; otherwise call [Ocgtk.Main.init] before creating widgets.

    Other OCaml threads and domains run while the loop waits for events. Only
    one thread at a time can run the loop.

    @see <https://docs.gtk.org/glib/main-loop.html> GLib Main Loop *)
module Main : sig
  type t
  (** Main loop handle *)

  val create : bool -> t
  (** [create is_running] creates a new main loop on the default context. If
      [is_running] is [true], the loop is immediately marked as running. *)

  val run : t -> unit
  (** [run loop] runs the main loop until {!quit} is called on it. Loops can be
      nested: calling [run] from inside a callback runs a new loop, and returns
      to the outer one when it quits.
      @raise Failure
        if another thread is running a main loop, and still is after a second.
  *)

  val iteration : bool -> bool
  (** [iteration may_block] runs a single iteration of the default main context.
      If [may_block] is [true], the iteration can block waiting for events.
      Returns [true] if events were dispatched. Identical to
      [Ocgtk.Main.iteration].
      @raise Failure
        if [may_block] is [true] and another thread is running a main loop, and
        still is after a second. *)

  val pending : unit -> bool
  (** Returns [true] if events are pending in the main loop *)

  val is_running : t -> bool
  (** [is_running loop] returns [true] if the loop is currently running *)

  val quit : t -> unit
  (** [quit loop] stops a running main loop. Does nothing if the loop isn't
      running yet, so a thread that finishes before {!run} starts has no effect.
      Such a thread can call [quit] in {!Idle.add}, which waits until the loop
      runs. *)

  val destroy : t -> unit
  (** [destroy loop] marks the loop as no longer usable, so that {!run} raises
      [Invalid_argument]. The other functions still work. You don't have to call
      this, because the garbage collector frees the loop. *)
end

(** Priority levels for timeouts and idle callbacks *)
val int_of_priority :
  [< `HIGH | `DEFAULT | `HIGH_IDLE | `DEFAULT_IDLE | `LOW ] -> int
(** Convert priority variant to integer value *)

(** {2 Timeout Callbacks} *)

(** Timeout callbacks - functions called after a specified time
    @see <https://docs.gtk.org/glib/func.timeout_add.html> g_timeout_add *)
module Timeout : sig
  type id
  (** Timeout source ID *)

  val add : ?prio:int -> ms:int -> callback:(unit -> bool) -> unit -> id
  (** [add ~ms ~callback] adds a timeout function that will be called every [ms]
      milliseconds. The [callback] should return [true] to continue being
      called, or [false] to be removed. An exception in the callback is logged
      as a GLib warning, and the timeout is removed.

      @param prio Optional priority (default: G_PRIORITY_DEFAULT)
      @param ms Interval in milliseconds
      @param callback Function to call, returns [true] to continue
      @raise Invalid_argument if [ms] is negative or more than 4294967295. *)

  val remove : id -> unit
  (** [remove id] removes the timeout with the given ID *)
end

(** {2 Idle Callbacks} *)

(** Idle callbacks - functions called when the main loop is idle
    @see <https://docs.gtk.org/glib/func.idle_add.html> g_idle_add *)
module Idle : sig
  type id
  (** Idle source ID *)

  val add : ?prio:int -> (unit -> bool) -> id
  (** [add callback] adds a function to be called whenever there are no higher
      priority events pending in the main loop. The [callback] should return
      [true] to continue being called, or [false] to be removed. An exception in
      the callback is logged as a GLib warning, and the callback is removed. Any
      thread or domain can call [add]; the callback runs on the main loop's
      thread.

      @param prio Optional priority (default: G_PRIORITY_DEFAULT_IDLE) *)

  val remove : id -> unit
  (** [remove id] removes the idle callback with the given ID *)
end

(** {2 Character Set Conversion} *)

(** Character Set Conversion
    @see <https://docs.gtk.org/glib/convert.html> Character Set Conversion *)
module Convert : sig
  type error =
    | NO_CONVERSION  (** Conversion between character sets not supported *)
    | ILLEGAL_SEQUENCE  (** Invalid byte sequence in conversion input *)
    | FAILED  (** Conversion failed for some reason *)
    | PARTIAL_INPUT  (** Partial character sequence at end of input *)
    | BAD_URI  (** URI is invalid *)
    | NOT_ABSOLUTE_PATH  (** Pathname is not an absolute path *)

  exception Error of error * string
  (** Exception raised when conversion fails *)

  val convert : string -> to_codeset:string -> from_codeset:string -> string
  (** [convert str ~to_codeset ~from_codeset] converts [str] from [from_codeset]
      to [to_codeset].
      @raise Error if conversion fails *)

  val locale_to_utf8 : string -> string
  (** [locale_to_utf8 str] converts [str] from the current locale's encoding to
      UTF-8. If the locale is already UTF-8, validates and returns the string
      unmodified.
      @raise Error if conversion fails or string is invalid *)

  val locale_from_utf8 : string -> string
  (** [locale_from_utf8 str] converts [str] from UTF-8 to the current locale's
      encoding. If the locale is already UTF-8, validates and returns the string
      unmodified.
      @raise Error if conversion fails or string is invalid UTF-8 *)

  val filename_to_utf8 : string -> string
  (** [filename_to_utf8 filename] converts a filename from the filesystem
      encoding to UTF-8.
      @raise Error if conversion fails *)

  val filename_from_utf8 : string -> string
  (** [filename_from_utf8 filename] converts a filename from UTF-8 to the
      filesystem encoding.
      @raise Error if conversion fails *)

  val get_charset : unit -> bool * string
  (** [get_charset ()] returns [(is_utf8, charset)] where [is_utf8] is [true] if
      the current locale uses UTF-8 encoding, and [charset] is the name of the
      character set. *)
end

(** {2 UTF-8 String Utilities} *)

(** UTF-8 String Utilities
    @see <https://docs.gtk.org/glib/utf8.html> Unicode Manipulation *)
module Utf8 : sig
  val validate : string -> bool
  (** [validate str] returns [true] if [str] is valid UTF-8 *)
end

(** {2 Application and Program Names} *)

val get_prgname : unit -> string option
(** Get the name of the program. This is typically argv[0]. Returns [None] if
    the program name has not been set. *)

val set_prgname : string -> unit
(** Set the name of the program. This name should not be localized. *)

val get_application_name : unit -> string option
(** Get the human-readable application name for display in the UI. Returns
    [None] if the application name has not been set. *)

val set_application_name : string -> unit
(** Set a human-readable name for the application. This name should be localized
    if possible and is intended for display to the user. *)
