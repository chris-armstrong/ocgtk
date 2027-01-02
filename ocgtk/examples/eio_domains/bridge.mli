(** Passes messages between a GTK domain and an Eio domain.

    GTK and Eio each have a loop that waits for events, so each gets a domain of
    its own. This module has one queue for each direction:

    {[
    let events = Bridge.To_ui.create ~capacity:1024 ~on_batch:update_widgets in
    let commands = Bridge.To_eio.create () in
    let io =
      Domain.spawn (fun () ->
          Eio_main.run (fun env -> serve env ~commands ~events))
    in
    let status = app#run None in
    Bridge.To_eio.send commands Quit;
    Domain.join io
    ]}

    Waking the other loop costs much more than adding a message to a queue. So a
    sender only wakes the receiver when the queue was empty, and the receiver
    takes everything in the queue at once.

    Messages from one sender arrive in the order they were sent. They are shared
    between the domains and not copied, so they should be immutable. They must
    not hold widgets that the Eio side would use, because GTK only works on its
    own thread. *)

(** Messages from Eio to GTK. *)
module To_ui : sig
  type 'a t

  val create : capacity:int -> on_batch:('a list -> unit) -> 'a t
  (** [create ~capacity ~on_batch] is an empty queue. The main loop calls
      [on_batch] with the waiting messages, oldest first. Update each widget
      once per batch and not once per message.

      A batch is delivered 10 ms after its first message, or as soon as the
      queue is full. A steady stream of messages then wakes GTK at most about
      100 times a second, unless it fills the queue. Input and drawing go first,
      so a fast sender doesn't freeze the window. *)

  val send : 'a t -> 'a -> unit
  (** Call this from a fibre. While [capacity] messages are waiting, it blocks
      the fibre until GTK has taken them. Without that limit, the queue would
      grow for as long as GTK is slower than the sender.

      The limit is exact when all senders are in one domain. Each further domain
      can exceed it by one message.

      GTK takes nothing once its loop has ended, so a blocked fibre must then be
      cancelled. *)
end

(** Messages from GTK to Eio. *)
module To_eio : sig
  type 'a t

  val create : unit -> 'a t

  val send : 'a t -> 'a -> unit
  (** Never blocks, so it is safe in a GTK callback. A callback can't wait for
      Eio: that uses an effect, and effects can't pass through GTK's C code. The
      queue has no limit for the same reason. *)

  val take_all : 'a t -> 'a list
  (** Call this from a fibre. Returns the waiting messages, oldest first, and
      blocks the fibre while there are none. Only one fibre should call it. *)
end
