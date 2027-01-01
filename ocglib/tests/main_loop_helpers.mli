(** Helpers for tests that run the GLib main loop next to other OCaml threads or
    domains.

    A test passes {!run_until} a function that starts a thread or domain, which
    calls {!allocate_for_a_while} and then reports that it has finished. If the
    main loop stops the other threads, that report never comes. *)

val run_until : ?timeout_ms:int -> ((unit -> unit) -> unit) -> bool
(** [run_until start] calls [start finish] and runs the main loop until [finish]
    is called, from any thread or domain. Returns [false] if that takes longer
    than [timeout_ms], which is 10 seconds by default. *)

val allocate_for_a_while : unit -> unit
(** Allocates enough for many garbage collections, which the other domains have
    to take part in. *)
