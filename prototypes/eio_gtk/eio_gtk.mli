(** Prototype: Eio fibers and GTK in the same domain.

    GLib's main loop does all the waiting, and Eio's io_uring scheduler is one
    of its sources. Linux only. *)

val run : ?priority:int -> ?budget_ns:int -> (Eio_unix.Stdenv.base -> 'a) -> 'a
(** [run main] runs [main] as the first fiber and returns its result once all
    fibers have ended. Use it in place of [Eio_main.run].

    GTK events are handled whenever no fiber is running. A fiber can also call
    [Application#run], [Glib.Main.run] or any other nested loop, and the other
    fibers keep running meanwhile.

    @param priority
      GLib priority of the fibers. The default is that of GTK's drawing.
    @param budget_ns
      How long fibers can run before GTK gets a turn. A single fiber that
      doesn't suspend can take longer. *)

val fork : sw:Eio.Switch.t -> (unit -> unit) -> unit
(** [fork ~sw fn] is [Eio.Fiber.fork ~sw fn] for use in a GTK callback, where
    Eio operations that suspend raise [Effect.Unhandled]. [fn] starts at once,
    and [fork] returns when it first suspends.
    @raise Invalid_argument if {!run} isn't running in this domain. *)
