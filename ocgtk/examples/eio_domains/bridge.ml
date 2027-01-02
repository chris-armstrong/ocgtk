open Ocglib

(* A lock-free queue, newest message first. *)
module Mailbox = struct
  type 'a t = 'a list Atomic.t

  let create () = Atomic.make []

  (* Returns whether the mailbox was empty. The sender that gets [true] has to
     wake the receiver. *)
  let rec push mailbox message =
    let waiting = Atomic.get mailbox in
    if Atomic.compare_and_set mailbox waiting (message :: waiting) then
      List.is_empty waiting
    else push mailbox message

  let take_all mailbox = List.rev (Atomic.exchange mailbox [])
end

module To_ui = struct
  (* Less than a frame on a 60 Hz screen, so the delay isn't visible. *)
  let collect_ms = 10
  let below_drawing = Glib.int_of_priority `DEFAULT_IDLE

  type 'a t = {
    mailbox : 'a Mailbox.t;
    waiting : int Atomic.t;
    has_space : Eio.Condition.t;
    capacity : int;
    on_batch : 'a list -> unit;
  }

  let create ~capacity ~on_batch =
    if capacity < 1 then invalid_arg "Bridge.To_ui.create: capacity";
    {
      mailbox = Mailbox.create ();
      waiting = Atomic.make 0;
      has_space = Eio.Condition.create ();
      capacity;
      on_batch;
    }

  let deliver queue =
    let batch = Mailbox.take_all queue.mailbox in
    let taken = List.length batch in
    let waiting = Atomic.fetch_and_add queue.waiting (-taken) in
    if waiting >= queue.capacity then Eio.Condition.broadcast queue.has_space;
    if taken > 0 then queue.on_batch batch

  let await_space queue =
    Eio.Condition.loop_no_mutex queue.has_space (fun () ->
        if Atomic.get queue.waiting < queue.capacity then Some () else None)

  let send queue message =
    if Atomic.get queue.waiting >= queue.capacity then await_space queue;
    let waiting = 1 + Atomic.fetch_and_add queue.waiting 1 in
    let deliver_once () =
      deliver queue;
      false
    in
    if Mailbox.push queue.mailbox message then
      ignore
        (Glib.Timeout.add ~prio:below_drawing ~ms:collect_ms
           ~callback:deliver_once ());
    (* The timeout still runs, and then takes what has been sent since. *)
    if waiting = queue.capacity then
      ignore (Glib.Idle.add ~prio:below_drawing deliver_once)
end

module To_eio = struct
  type 'a t = { mailbox : 'a Mailbox.t; has_messages : Eio.Condition.t }

  let create () =
    { mailbox = Mailbox.create (); has_messages = Eio.Condition.create () }

  let send queue message =
    if Mailbox.push queue.mailbox message then
      Eio.Condition.broadcast queue.has_messages

  let take_all queue =
    Eio.Condition.loop_no_mutex queue.has_messages (fun () ->
        match Mailbox.take_all queue.mailbox with
        | [] -> None
        | batch -> Some batch)
end
