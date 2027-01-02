open Eio.Std

module Fiber_context = Eio.Private.Fiber_context
module Trace = Eio.Private.Trace

module Suspended = Eio_utils.Suspended
module Zzz = Eio_utils.Zzz
module Lf_queue = Eio_utils.Lf_queue

let probe = ref None

let op_supported op =
  Uring.op_supported (Option.get !probe) op

type exit = [`Exit_scheduler]

(* Type of user-data attached to jobs. *)
type io_job =
  | Job_no_cancel : Uring.Res.t Suspended.t -> io_job
  | Cancel_job : io_job
  | Job : Uring.Res.t Suspended.t -> io_job     (* A negative result indicates error, and may report cancellation *)
  | Job_fn : 'a Suspended.t * (Uring.Res.t -> [`Exit_scheduler]) -> io_job
  (* When done, remove the cancel_fn from [Suspended.t] and call the callback (unless cancelled). *)

type runnable =
  | IO : runnable
  | Thread : 'a Suspended.t * 'a -> runnable
  | Failed_thread : 'a Suspended.t * exn -> runnable

type t = {
  uring: io_job Uring.t;
  mem: Fixed.region option;
  io_q: (t -> unit) Queue.t;     (* waiting for room on [uring] *)
  mem_q : Fixed.chunk Eio.Private.Single_waiter.t Lwt_dllist.t;

  (* The queue of runnable fibers ready to be resumed. Note: other domains can also add work items here. *)
  run_q : runnable Lf_queue.t;

  (* When adding to [run_q] from another domain, this domain may be sleeping and so won't see the event.
     In that case, [need_wakeup = true] and you must signal using [eventfd]. *)
  eventfd : Eio_unix.Private.Rcfd.t;

  signal_r : Eio_unix.Private.Signal_fd.t;

  (* If [false], the main thread will check [run_q] before sleeping again
     (possibly because an event has been or will be sent to [eventfd]).
     It can therefore be set to [false] in either of these cases:
     - By the receiving thread because it will check [run_q] before sleeping, or
     - By the sending thread because it will signal the main thread later *)
  need_wakeup : bool Atomic.t;

  sleep_q: Zzz.t;
  
  thread_pool : Eio_unix.Private.Thread_pool.t;
}

type _ Effect.t +=
  | Enter : (t -> 'a Suspended.t -> unit) -> 'a Effect.t
  | Cancel : io_job Uring.job -> unit Effect.t
  | Get : t Effect.t

let get () = Effect.perform Get

let wake_buffer =
  let b = Bytes.create 8 in
  Bytes.set_int64_ne b 0 1L;
  b

(* This can be called from any systhread (including ones not running Eio),
   and also from signal handlers or GC finalizers. It must not take any locks. *)
let wakeup t =
  Atomic.set t.need_wakeup false; (* [t] will check [run_q] after getting the event below *)
  Eio_unix.Private.Rcfd.use t.eventfd
    (fun fd ->
       let sent = Unix.single_write fd wake_buffer 0 8 in
       assert (sent = 8)
    )
    ~if_closed:ignore   (* Domain has shut down (presumably after handling the event) *)

(* Safe to call from anywhere (other systhreads, domains, signal handlers, GC finalizers) *)
let enqueue_thread st k x =
  Lf_queue.push st.run_q (Thread (k, x));
  if Atomic.get st.need_wakeup then wakeup st

(* Safe to call from anywhere (other systhreads, domains, signal handlers, GC finalizers) *)
let enqueue_failed_thread st k ex =
  Lf_queue.push st.run_q (Failed_thread (k, ex));
  if Atomic.get st.need_wakeup then wakeup st

(* Can only be called from our own domain, so no need to check for wakeup. *)
let enqueue_at_head st k x =
  Lf_queue.push_head st.run_q (Thread (k, x))

let enter op fn =
  Trace.suspend_fiber op;
  Effect.perform (Enter fn)

let submit uring =
  if Uring.sqe_ready uring > 0 then
    Trace.with_span "submit" (fun () -> Uring.submit uring)
  else
    0

let rec enqueue_job t fn =
  match fn () with
  | Some _ as r -> r
  | None ->
    if submit t.uring > 0 then enqueue_job t fn
    else None

(* Cancellations always come from the same domain, so no need to send wake events here. *)
let rec enqueue_cancel job t =
  Trace.log "cancel";
  match enqueue_job t (fun () -> Uring.cancel t.uring job Cancel_job) with
  | None -> Queue.push (fun t -> enqueue_cancel job t) t.io_q
  | Some _ -> ()

let cancel job = Effect.perform (Cancel job)

(* Cancellation

   For operations that can be cancelled we need to set the fiber's cancellation function.
   The typical sequence is:

   1. We submit an operation, getting back a uring job (needed for cancellation).
   2. We set the cancellation function. The function uses the uring job to cancel.

   When the job completes, we clear the cancellation function. The function
   must have been set by this point because we don't poll for completions until
   the above steps have finished.

   If the context is cancelled while the operation is running, the function will get removed and called,
   which will submit a cancellation request to uring. We know the job is still valid at this point because
   we clear the cancel function when it completes.

   If the operation completes before Linux processes the cancellation, we get [ENOENT], which we ignore. *)

(* [with_cancel_hook ~action t fn] calls [fn] to create a job,
   then sets the fiber's cancel function to cancel it.
   If [action] is already cancelled, it schedules [action] to be discontinued.
   @return Whether to retry the operation later, once there is space. *)
let with_cancel_hook ~action t fn =
  match Fiber_context.get_error action.Suspended.fiber with
  | Some ex -> enqueue_failed_thread t action ex; false
  | None ->
    match enqueue_job t fn with
    | None -> true
    | Some job ->
      Fiber_context.set_cancel_fn action.fiber (fun _ -> cancel job);
      false

let submit_pending_io st =
  match Queue.take_opt st.io_q with
  | None -> ()
  | Some fn ->
    Trace.log "submit_pending_io";
    fn st

(* Each fiber returns here when it suspends or ends, and so control goes back to
   whoever resumed it. [step] picks what runs next. Upstream Eio runs the next
   fiber from here instead, and only returns when the whole loop has finished. *)
let schedule (_ : t) : [`Exit_scheduler] = `Exit_scheduler

let handle_complete st ~runnable (result : Uring.Res.t) : [`Exit_scheduler] =
  submit_pending_io st;                       (* If something was waiting for a slot, submit it now. *)
  match runnable with
  | Job k ->
    Fiber_context.clear_cancel_fn k.fiber;
    if (result :> int) >= 0 then Suspended.continue k result
    else (
      match Fiber_context.get_error k.fiber with
        | None -> Suspended.continue k result
        | Some e ->
          (* If cancelled, report that instead. *)
          Suspended.discontinue k e
    )
  | Job_no_cancel k ->
    Suspended.continue k result
  | Cancel_job ->
    (* We don't care about the result of the cancel operation, and there's nowhere to send it.
       The possibilities are:
       0     : Operation cancelled successfully
       -2    : ENOENT - operation completed before cancel took effect
       -114  : EALREADY - operation already in progress *)
    schedule st
  | Job_fn (k, f) ->
    Fiber_context.clear_cancel_fn k.fiber;
    (* Should we only do this on error, to avoid losing the return value?
       We already do that with rw jobs. *)
    match Fiber_context.get_error k.fiber with
    | None -> f result
    | Some e -> Suspended.discontinue k e

(* Runs one fiber or timer. Never blocks.
   After [`Wait], [need_wakeup] is set, and so another domain or a GTK callback
   that makes a fiber ready sends an event. *)
let step ({run_q; sleep_q; mem_q; uring; _} as st) =
  let resumed `Exit_scheduler = `Again in
  match Lf_queue.pop run_q with
  | None -> assert false    (* We should always have an IO job, at least *)
  | Some Thread (k, v) ->
    Fiber_context.clear_cancel_fn k.fiber;
    resumed (Suspended.continue k v)
  | Some Failed_thread (k, ex) ->
    Fiber_context.clear_cancel_fn k.fiber;
    resumed (Suspended.discontinue k ex)
  | Some IO ->
    (* The IO job is always put back before a fiber runs: the fiber can run a
       nested GLib loop, which calls [step] again. *)
    match Zzz.pop ~now:(Mtime_clock.now ()) sleep_q with
    | `Due k ->
      Lf_queue.push run_q IO;
      begin match k with
        | Fiber k -> resumed (Suspended.continue k ())
        | Fn fn -> fn (); `Again
      end
    | `Wait_until _ | `Nothing as next_due ->
      match Uring.get_cqe_nonblocking uring with
      | Some { data = runnable; result } ->
        Lf_queue.push run_q IO;
        resumed (handle_complete st ~runnable result)
      | None ->
        if not (Lf_queue.is_empty run_q) then (
          ignore (submit uring : int);
          Lf_queue.push run_q IO;
          `Again
        ) else if next_due = `Nothing && Uring.active_ops uring = 0 then (
          assert (Lwt_dllist.length mem_q = 0);
          Lf_queue.close run_q;
          `Finished
        ) else (
          Atomic.set st.need_wakeup true;
          let is_idle = Lf_queue.is_empty run_q in
          if not is_idle then Atomic.set st.need_wakeup false;
          Lf_queue.push run_q IO;
          if is_idle then `Wait next_due else `Again
        )

(* The normal Eio loop, which waits in io_uring. *)
let wait_in_uring st ~start =
  start ();
  let rec loop () =
    match step st with
    | `Again -> loop ()
    | `Finished -> ()
    | `Wait next_due ->
      let timeout =
        match next_due with
        (* A timeout is always set: see https://github.com/ocaml-multicore/eio/issues/732 *)
        | `Nothing -> 1e9
        | `Wait_until time ->
          let time = Mtime.to_uint64_ns time in
          let now = Mtime.to_uint64_ns (Mtime_clock.now ()) in
          Int64.to_float (Int64.sub time now) /. 1e9
      in
      let result = Uring.wait ~timeout st.uring in
      Atomic.set st.need_wakeup false;
      begin match result with
        | None -> ()
        | Some { data = runnable; result } ->
          let `Exit_scheduler = handle_complete st ~runnable result in ()
      end;
      loop ()
  in
  loop ()

(* Another event loop does the waiting. [ready] is an eventfd that the kernel
   signals when it adds a completion to the ring. *)
type embedded = {
  st : t;
  ready : Unix.file_descr;
  mutable start : (unit -> unit) option;     (* Until the first step *)
}

let was_signalled fd =
  match Unix.read fd (Bytes.create 8) 0 8 with
  | _ -> true
  | exception Unix.Unix_error ((EAGAIN | EWOULDBLOCK), _, _) -> false
  | exception Unix.Unix_error (EINTR, _, _) -> true

let step_embedded t =
  Atomic.set t.st.need_wakeup false;
  match t.start with
  | Some start -> t.start <- None; start (); `Ready
  | None ->
    match step t.st with
    | `Again -> `Ready
    | `Finished -> `Finished
    | `Wait next_due ->
      (* Anything that completed since [step] looked makes one of these true. *)
      let submitted = submit t.st.uring > 0 in
      if was_signalled t.ready || submitted then `Ready
      else match next_due with
        | `Nothing -> `Wait None
        | `Wait_until time -> `Wait (Some time)

let rec enqueue_poll_add fd poll_mask st action =
  Trace.log "poll_add";
  let retry = with_cancel_hook ~action st (fun () ->
      Uring.poll_add st.uring fd poll_mask (Job action)
    )
  in
  if retry then (* wait until an sqe is available *)
    Queue.push (fun st -> enqueue_poll_add fd poll_mask st action) st.io_q

let rec enqueue_poll_add_unix fd poll_mask st action cb =
  Trace.log "poll_add";
  let retry = with_cancel_hook ~action st (fun () ->
      Uring.poll_add st.uring fd poll_mask (Job_fn (action, cb))
    )
  in
  if retry then (* wait until an sqe is available *)
    Queue.push (fun st -> enqueue_poll_add_unix fd poll_mask st action cb) st.io_q

let rec enqueue_readv args st action =
  let (file_offset,fd,bufs) = args in
  let retry = with_cancel_hook ~action st (fun () ->
      Uring.readv st.uring ~file_offset fd bufs (Job action))
  in
  if retry then (* wait until an sqe is available *)
    Queue.push (fun st -> enqueue_readv args st action) st.io_q

let read_eventfd fd buf =
  let res = enter "read_eventfd" (enqueue_readv (Optint.Int63.zero, fd, [buf])) in
  let res = Uring.Res.int_exn res "readv" "" in
  if res = 0 then (
    raise End_of_file
  ) else (
    res
  )

let monitor_event_fd t =
  let buf = Cstruct.create 8 in
  Eio_unix.Private.Rcfd.use ~if_closed:(fun () -> failwith "event_fd closed!") t.eventfd @@ fun fd ->
  while true do
    let got = read_eventfd fd buf in
    assert (got = 8);
    (* We just go back to sleep now, but this will cause the scheduler to look
       at the run queue again and notice any new items. *)
  done;
  assert false

let monitor_signal_fd t =
  let buf = Cstruct.create 8 in
  let fd = t.signal_r in
  while true do
    try
      ignore(read_eventfd (fd :> Unix.file_descr) buf : int);
      (* We can just go back to sleep now; OCaml will have already run any
         pending signal handlers. *)
    with Unix.Unix_error (EAGAIN, _, _) ->
      (* Presumably an io_uring bug. Seen while running stress/stress_signal.exe. *)
      ()
  done;
  assert false

let run ?(loop=wait_in_uring) ~extra_effects st main arg =
  let rec fork ~new_fiber:fiber fn =
    let open Effect.Deep in
    Trace.fiber (Fiber_context.tid fiber);
    match_with fn ()
      { retc = (fun () -> Fiber_context.destroy fiber; schedule st);
        exnc = (fun ex ->
            Fiber_context.destroy fiber;
            Printexc.raise_with_backtrace ex (Printexc.get_raw_backtrace ())
          );
        effc = fun (type a) (e : a Effect.t) : ((a, _) continuation -> _) option ->
          match e with
          | Get -> Some (fun k -> continue k st)
          | Enter fn -> Some (fun k ->
              match Fiber_context.get_error fiber with
              | Some e -> discontinue k e
              | None ->
                let k = { Suspended.k; fiber } in
                fn st k;
                schedule st
            )
          | Cancel job -> Some (fun k ->
              enqueue_cancel job st;
              continue k ()
            )
          | Eio.Private.Effects.Get_context -> Some (fun k -> continue k fiber)
          | Eio.Private.Effects.Suspend f -> Some (fun k ->
              let k = { Suspended.k; fiber } in
              f fiber (function
                  | Ok v -> enqueue_thread st k v
                  | Error ex -> enqueue_failed_thread st k ex
                );
              schedule st
            )
          | Eio.Private.Effects.Fork (new_fiber, f) -> Some (fun k ->
              let k = { Suspended.k; fiber } in
              enqueue_at_head st k ();
              fork ~new_fiber f
            )
          | Eio_unix.Private.Await_readable fd -> Some (fun k ->
              match Fiber_context.get_error fiber with
              | Some e -> discontinue k e
              | None ->
                let k = { Suspended.k; fiber } in
                enqueue_poll_add_unix fd Uring.Poll_mask.(pollin + pollerr) st k (fun res ->
                    match Uring.Res.int_result res with
                    | Ok _ -> Suspended.continue k ()
                    | Error e -> Suspended.discontinue k (Unix.Unix_error (e, "await_readable", ""))
                  );
                schedule st
            )
          | Eio_unix.Private.Await_writable fd -> Some (fun k ->
              match Fiber_context.get_error fiber with
              | Some e -> discontinue k e
              | None ->
                let k = { Suspended.k; fiber } in
                enqueue_poll_add_unix fd Uring.Poll_mask.(pollout + pollerr) st k (fun res ->
                    match Uring.Res.int_result res with
                    | Ok _ -> Suspended.continue k ()
                    | Error e -> Suspended.discontinue k (Unix.Unix_error (e, "await_writable", ""))
                  );
                schedule st
            )
          | Eio_unix.Private.Thread_pool.Run_in_systhread fn -> Some (fun k ->
              let k = { Suspended.k; fiber } in
              let enqueue x = enqueue_thread st k (x, st.thread_pool) in
              Eio_unix.Private.Thread_pool.submit st.thread_pool ~ctx:fiber ~enqueue fn;
              schedule st
            )
          | e -> extra_effects.effc e
      }
  in
  let result = ref None in
  let () =
    Domain_local_await.using
      ~prepare_for_await:Eio_utils.Dla.prepare_for_await
      ~while_running:(fun () ->
        loop st ~start:(fun () ->
          let `Exit_scheduler = fork ~new_fiber:(Fiber_context.make_root ()) (fun () ->
            Switch.run_protected ~name:"eio_linux" (fun sw ->
                Fiber.fork_daemon ~sw (fun () -> monitor_event_fd st);
                Fiber.fork_daemon ~sw (fun () -> monitor_signal_fd st);
                match Eio_unix.Private.Thread_pool.run st.thread_pool (fun () -> main arg) with
                | x -> result := Some (Ok x)
                | exception ex ->
                  let bt = Printexc.get_raw_backtrace () in
                  result := Some (Error (ex, bt))
              )
          ) in ())
      )
  in
  match !result with
  | None -> failwith "The host loop returned before Eio finished"
  | Some Ok x -> x
  | Some Error (ex, bt) -> Printexc.raise_with_backtrace ex bt

type config = {
  queue_depth : int;
  fixed_buffer : Eio_unix.Backend_config.fixed_buffer option;
  polling_timeout : int option;
}

let default_config =
  { queue_depth = 64; fixed_buffer = None; polling_timeout = None }

external eio_eventfd : int -> Unix.file_descr = "caml_eio_eventfd"

let no_fallback (`Msg msg) = failwith msg

let run_embedded ~host st ~start =
  let ready = eio_eventfd 0 in
  Fun.protect ~finally:(fun () -> Unix.close ready) @@ fun () ->
  Unix.set_nonblock ready;
  Uring.register_eventfd st.uring ready;
  host { st; ready; start = Some start }

let with_eventfd fn =
  let eventfd = Eio_unix.Private.Rcfd.make (eio_eventfd 0) in
  let close () =
    if not (Eio_unix.Private.Rcfd.close eventfd) then failwith "eventfd already closed!"
  in
  match fn eventfd with
  | x -> close (); x
  | exception ex ->
    let bt = Printexc.get_raw_backtrace () in
    close ();
    Printexc.raise_with_backtrace ex bt

(* With [defer_taskrun], wake-ups from another domain reached a loop that waits
   outside io_uring milliseconds late (Linux 6.18). *)
let uring_create ~embedded ~queue_depth ?polling_timeout () =
  if embedded then Uring.create ~queue_depth ?polling_timeout () else
  let flags = Uring.Setup_flags.(single_issuer + defer_taskrun + taskrun_flag) in (* Requires Linux >= 6.1 *)
  match Uring.create ~queue_depth ~flags ?polling_timeout () with
  | exception Unix.Unix_error(EINVAL, _, _) -> Uring.create ~queue_depth ?polling_timeout ()
  | x -> x

let with_sched ?(fallback=no_fallback) ?(embedded=false) config fn =
  let { queue_depth; fixed_buffer; polling_timeout } = config in
  match uring_create ~embedded ~queue_depth ?polling_timeout () with
  | exception Unix.Unix_error(ENOSYS, _, _) -> fallback (`Msg "io_uring is not available on this system")
  | exception Unix.Unix_error(EPERM, _, _) -> fallback (`Msg "io_uring is not available (permission denied)")
  | exception Unix.Unix_error(ENOMEM, _, _) -> fallback (`Msg "io_uring is not available (ENOMEM)")
  | uring ->
    let probe =
      match !probe with
      | Some p -> p
      | None ->
        let p = Uring.get_probe uring in
        probe := Some p;
        p
    in
    if not (Uring.op_supported probe Uring.Op.msg_ring) then (
      Uring.exit uring;
      fallback (`Msg "Linux >= 5.18 is required for io_uring support")
    ) else (
      match
        let mem =
          match fixed_buffer with
          | None -> None
          | Some { block_size; n_blocks } ->
            let fixed_buf_len = block_size * n_blocks in
            let buf = Bigarray.(Array1.create char c_layout fixed_buf_len) in
            match Uring.set_fixed_buffer uring buf with
            | Ok () ->
              Some (Fixed.init ~block_size buf)
            | Error `ENOMEM ->
              None
        in
        let run_q = Lf_queue.create () in
        Lf_queue.push run_q IO;
        let sleep_q = Zzz.create () in
        let io_q = Queue.create () in
        let mem_q = Lwt_dllist.create () in
        with_eventfd @@ fun eventfd ->
        let signal_r = Eio_unix.Private.Signal_fd.get_singleton () in
        let thread_pool = Eio_unix.Private.Thread_pool.create ~sleep_q in
        fn { mem; uring; run_q; io_q; mem_q; eventfd; signal_r; need_wakeup = Atomic.make false; sleep_q; thread_pool }
      with
      | x -> Uring.exit uring; x
      | exception ex ->
        let bt = Printexc.get_raw_backtrace () in
        begin
          try Uring.exit uring
          with ex2 ->
            let bt2 = Printexc.get_raw_backtrace () in
            raise (Eio.Exn.Multiple [(ex2, bt2); (ex, bt)])
        end;
        Printexc.raise_with_backtrace ex bt
    )
