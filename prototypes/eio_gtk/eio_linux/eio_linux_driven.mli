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

(** Runs the scheduler from another event loop. This is the only addition to the
    interface of upstream Eio. *)
module Driver : sig
  type t

  val run :
    driver:(t -> unit) ->
    ?config:Eio_unix.Backend_config.t ->
    (stdenv -> 'a) ->
    'a
  (** [run ~driver main] is {!val:Eio_linux_driven.run}, except that [driver] does the
      waiting. [driver] must call {!start} once and {!run_ready} until it returns
      [`Finished]. *)

  val start : t -> unit
  (** Starts the main fiber and runs it until it suspends. *)

  val set_eventfd : t -> Unix.file_descr -> unit
  (** Makes the kernel signal this eventfd when an IO operation completes. *)

  val run_ready :
    t -> budget_ns:int -> [ `Again | `Wait of int option | `Finished ]
  (** Runs the fibers that are ready, for about [budget_ns]. Never blocks.
      [`Again] means that more are ready. [`Wait ns] means that the next timer is
      due in [ns] nanoseconds. *)

  val fork_root : t -> (unit -> unit) -> unit
  (** Runs a new fiber until it suspends. Can be called outside a fiber. *)
end
