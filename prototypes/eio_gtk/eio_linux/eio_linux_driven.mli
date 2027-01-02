(** Eio backend using Linux's io_uring.

    You will normally not use this module directly.
    Instead, use {!Eio_main.run} to start an event loop and then use the API in the {!Eio} module.

    However, it is possible to use this module directly if you only want to support recent versions of Linux. *)

(*
 * Copyright (C) 2020-2021 Anil Madhavapeddy
 *
 * Permission to use, copy, modify, and distribute this software for any
 * purpose with or without fee is hereby granted, provided that the above
 * copyright notice and this permission notice appear in all copies.
 *
 * THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
 * WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
 * MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
 * ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
 * WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
 * ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
 * OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 *)

(** {1 Main Loop} *)

type stdenv = Eio_unix.Stdenv.base

val run :
  ?config:Eio_unix.Backend_config.t ->
  ?queue_depth:int ->
  ?n_blocks:int ->
  ?block_size:int ->
  ?polling_timeout:int ->
  ?fallback:([`Msg of string] -> 'a) ->
  (stdenv -> 'a) -> 'a
(** Run an event loop using io_uring.

    Uses {!Uring.create} to create the io_uring.

    Note that if Linux resource limits prevent the requested fixed buffer from being allocated
    then [run] will continue without one (and log a warning).

    For portable code, you should use {!Eio_main.run} instead, which will use this automatically
    if running on Linux with a recent-enough kernel version.

    @param config   Configuration settings to use. Since 1.7.
    @param fallback Call this instead if io_uring is not available for some reason.
                    The argument is a message describing the problem (for logging).
                    The default simply raises an exception.

    @param queue_depth          Deprecated; use [config] instead.
    @param n_blocks             Deprecated; use [config] instead.
    @param block_size           Deprecated; use [config] instead.
    @param polling_timeout      Deprecated; use [config] instead. *)

module Low_level = Low_level

(** Runs Eio inside another event loop, such as a GUI toolkit's. Experimental. *)
module Embed : sig
  type t

  val run :
    ?config:Eio_unix.Backend_config.t ->
    host:(t -> unit) ->
    (stdenv -> 'a) ->
    'a
  (** [run ~host main] is like [Eio_linux.run main], except that [host] does the
      waiting. [host t] must call [step t] until it returns [`Finished].
      @raise Failure if [host] returns before that. *)

  val step : t -> [ `Ready | `Wait of Mtime.t option | `Finished ]
  (** Runs at most one fiber, until it suspends. Never blocks.
      - [`Ready]: call [step] again when convenient.
      - [`Wait time]: call it again at [time], or when {!fd} becomes readable.
      - [`Finished]: [main] and all other fibers have ended.

      Only call it from the domain that called {!run}. A fiber can run the host's
      loop itself. The host then has to call [step] again from there, or the other
      fibers wait until that loop ends. *)

  val fd : t -> Unix.file_descr
  (** Readable when [step] has something to do after [`Wait]. Only poll it: [step]
      clears it. *)
end
