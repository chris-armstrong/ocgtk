(** Tests for Eio fibers that share GTK's domain. *)

open Alcotest
open Ocgtk
open Eio.Std

let count_ticks ~ms =
  let ticks = ref 0 in
  let tick () =
    incr ticks;
    true
  in
  (ticks, Glib.Timeout.add ~ms ~callback:tick ())

(* -- The scheduler -- *)

let test_result () =
  check int "first run" 1 (Eio_gtk.run (fun _ -> 1));
  check_raises "an exception leaves run" Exit (fun () ->
      Eio_gtk.run (fun _ -> raise Exit));
  check int "run works again" 2 (Eio_gtk.run (fun _ -> 2))

let test_timers () =
  let order = ref [] in
  Eio_gtk.run (fun env ->
      let after s name () =
        Eio.Time.sleep env#clock s;
        order := name :: !order
      in
      let started = Unix.gettimeofday () in
      Fiber.all [ after 0.06 "c"; after 0.02 "a"; after 0.04 "b" ];
      let elapsed = Unix.gettimeofday () -. started in
      check bool "takes as long as the longest" true
        (elapsed >= 0.06 && elapsed < 0.5));
  check (list string) "order" [ "a"; "b"; "c" ] (List.rev !order)

let test_cancel () =
  Eio_gtk.run (fun env ->
      let result =
        Eio.Time.with_timeout env#clock 0.03 (fun () ->
            Switch.run @@ fun sw ->
            let r, _w = Eio_unix.pipe sw in
            Ok (Eio.Flow.single_read r (Cstruct.create 1)))
      in
      check bool "a read is cancelled" true (result = Error `Timeout))

let test_io () =
  Eio_gtk.run (fun env ->
      Switch.run @@ fun sw ->
      let addr = `Tcp (Eio.Net.Ipaddr.V4.loopback, 0) in
      let server = Eio.Net.listen env#net ~sw ~backlog:50 addr in
      Fiber.fork_daemon ~sw (fun () ->
          Eio.Net.run_server server ~on_error:raise (fun flow _ ->
              Eio.Flow.copy flow flow));
      let data = String.init 1_000_000 (fun i -> Char.chr (i land 0xff)) in
      let echo () =
        Switch.run @@ fun sw ->
        let addr = Eio.Net.listening_addr server in
        let flow = Eio.Net.connect env#net ~sw addr in
        let send () =
          Eio.Flow.copy_string data flow;
          Eio.Flow.shutdown flow `Send
        in
        let _, got = Fiber.pair send (fun () -> Eio.Flow.read_all flow) in
        check bool "echoed" true (String.equal got data)
      in
      Fiber.all (List.init 20 (fun _ -> echo));
      let path = Eio.Path.(env#cwd / "test_eio_gtk.tmp") in
      Eio.Path.save ~create:(`Or_truncate 0o600) path data;
      check bool "file" true (String.equal data (Eio.Path.load path));
      Eio.Path.unlink path;
      let out =
        Eio.Process.parse_out env#process_mgr Eio.Buf_read.line
          [ "echo"; "hello" ]
      in
      check string "process" "hello" out;
      check int "systhread" 3
        (Eio_unix.run_in_systhread (fun () ->
             Thread.delay 0.02;
             3));
      check int "Eio in another domain" 4
        (Eio.Domain_manager.run env#domain_mgr (fun () ->
             Fiber.yield ();
             4)))

let test_other_domain_wakes () =
  Eio_gtk.run (fun _ ->
      for i = 1 to 200 do
        let promise, resolver = Promise.create () in
        let domain = Domain.spawn (fun () -> Promise.resolve resolver i) in
        check int "value" i (Promise.await promise);
        Domain.join domain
      done)

let test_ocaml_signal () =
  Eio_gtk.run (fun env ->
      let has_run = ref false in
      let previous =
        Sys.signal Sys.sigusr1 (Signal_handle (fun _ -> has_run := true))
      in
      Unix.kill (Unix.getpid ()) Sys.sigusr1;
      Eio.Time.sleep env#clock 0.05;
      Sys.set_signal Sys.sigusr1 previous;
      check bool "the handler ran" true !has_run)

(* -- Hosts other than GLib -- *)

module Embed = Eio_linux_driven.Embed

let rec select_host eio =
  match Embed.step eio with
  | `Finished -> ()
  | `Ready -> select_host eio
  | `Wait due ->
      let timeout =
        match due with
        | None -> -1.
        | Some time ->
            let now = Mtime_clock.now () in
            if Mtime.is_later now ~than:time then 0.
            else Mtime.Span.to_float_ns (Mtime.span now time) /. 1e9
      in
      ignore (Unix.select [ Embed.fd eio ] [] [] timeout);
      select_host eio

let test_select_host () =
  Embed.run ~host:select_host (fun env ->
      let got =
        Switch.run @@ fun sw ->
        let r, w = Eio_unix.pipe sw in
        Fiber.both
          (fun () ->
            Eio.Time.sleep env#clock 0.02;
            Eio.Flow.copy_string "hello" w;
            Eio.Flow.close w)
          (fun () -> check string "pipe" "hello" (Eio.Flow.read_all r));
        Eio.Domain_manager.run env#domain_mgr (fun () -> 5)
      in
      check int "other domain" 5 got)

let test_host_stops_early () =
  let host eio = ignore (Embed.step eio) in
  let outcome =
    match Embed.run ~host (fun _ -> Fiber.yield ()) with
    | () -> "returned"
    | exception _ -> "raised"
  in
  check string "the host's mistake is reported" "raised" outcome

(* -- Callbacks -- *)

let test_glib_runs_too () =
  Eio_gtk.run (fun env ->
      let ticks, id = count_ticks ~ms:5 in
      Eio.Time.sleep env#clock 0.2;
      Glib.Timeout.remove id;
      check bool "timeouts run while a fiber sleeps" true (!ticks >= 10))

let test_busy_fibers () =
  Eio_gtk.run (fun env ->
      let ticks, id = count_ticks ~ms:5 in
      let spin () =
        while true do
          Fiber.yield ()
        done
      in
      Fiber.first spin (fun () -> Eio.Time.sleep env#clock 0.2);
      Glib.Timeout.remove id;
      check bool "timeouts run while fibers are busy" true (!ticks >= 10))

let test_await_in_callback () =
  Eio_gtk.run (fun env ->
      let outcome = ref "nothing" in
      let promise, resolver = Promise.create () in
      let callback () =
        (outcome :=
           try
             Promise.await promise;
             "waited"
           with Effect.Unhandled _ -> "unhandled");
        false
      in
      ignore (Glib.Idle.add callback : Glib.Idle.id);
      Eio.Time.sleep env#clock 0.03;
      Promise.resolve resolver ();
      check string "an unresolved promise" "unhandled" !outcome;
      ignore (Glib.Idle.add callback : Glib.Idle.id);
      Eio.Time.sleep env#clock 0.03;
      check string "a resolved promise" "waited" !outcome)

let test_wake_from_callback () =
  Eio_gtk.run (fun _ ->
      let promise, resolver = Promise.create () in
      let stream = Eio.Stream.create 1 in
      let callback () =
        Promise.resolve resolver ();
        Eio.Stream.add stream "item";
        false
      in
      ignore (Glib.Timeout.add ~ms:20 ~callback () : Glib.Timeout.id);
      Promise.await promise;
      check string "stream" "item" (Eio.Stream.take stream))

let test_fork_in_callback () =
  Eio_gtk.run (fun env ->
      let log = ref [] in
      let add line = log := line :: !log in
      let finished, finish = Promise.create () in
      Switch.run @@ fun sw ->
      let callback () =
        Eio_gtk.fork ~sw (fun () ->
            add "fiber starts";
            Eio.Time.sleep env#clock 0.02;
            add "fiber ends";
            Promise.resolve finish ());
        add "callback returns";
        false
      in
      ignore (Glib.Idle.add callback : Glib.Idle.id);
      Promise.await finished;
      check (list string) "order"
        [ "callback returns"; "fiber starts"; "fiber ends" ]
        (List.rev !log))

let test_fork_failure () =
  check_raises "the switch gets the exception" Exit (fun () ->
      Eio_gtk.run (fun _ ->
          Switch.run @@ fun sw ->
          let callback () =
            Eio_gtk.fork ~sw (fun () -> raise Exit);
            false
          in
          ignore (Glib.Idle.add callback : Glib.Idle.id);
          Fiber.await_cancel ()));
  let sw = Eio_gtk.run (fun _ -> Switch.run Fun.id) in
  check_raises "without a running loop"
    (Invalid_argument "Eio_gtk.fork: Eio_gtk.run isn't running here") (fun () ->
      Eio_gtk.fork ~sw ignore)

(* -- Nested loops -- *)

let quit_after env s loop () =
  Eio.Time.sleep env#clock s;
  Glib.Main.quit loop

let test_nested_loop () =
  Eio_gtk.run (fun env ->
      let count = ref 0 in
      let work () =
        while true do
          Eio.Time.sleep env#clock 0.005;
          incr count
        done
      in
      let nested () =
        let loop = Glib.Main.create false in
        Fiber.both (quit_after env 0.1 loop) (fun () ->
            Glib.Main.run loop;
            check bool "fibers ran in the nested loop" true (!count >= 5))
      in
      Fiber.first work nested)

(* A loop can only return once the loops that started inside it have. *)
let test_nested_loops_end_in_reverse () =
  Eio_gtk.run (fun env ->
      let log = ref [] in
      let started = Unix.gettimeofday () in
      let run_loop name ~delay ~length () =
        Eio.Time.sleep env#clock delay;
        let loop = Glib.Main.create false in
        Fiber.both (quit_after env length loop) (fun () ->
            Glib.Main.run loop;
            log := (name, Unix.gettimeofday () -. started) :: !log)
      in
      Fiber.both
        (run_loop "outer" ~delay:0. ~length:0.03)
        (run_loop "inner" ~delay:0.01 ~length:0.15);
      check (list string) "order" [ "inner"; "outer" ] (List.rev_map fst !log);
      check bool "the outer loop ended late" true
        (List.assoc "outer" !log >= 0.15))

(* -- GTK -- *)

let test_application =
  Gtk_test_helpers.require_gtk @@ fun () ->
  let label_text = ref "" and frames = ref 0 and background = ref 0 in
  let status =
    Eio_gtk.run (fun env ->
        Switch.run @@ fun sw ->
        let app =
          Application.new_ (Some "org.ocgtk.test.eio") [ `NON_UNIQUE ]
        in
        let activate () =
          let window = Window.new_ () in
          let label = Label.new_ (Some "start") in
          let button = Button.new_ () in
          let box = Box.new_ `VERTICAL 0 in
          box#append (label :> Widget.widget_t);
          box#append (button :> Widget.widget_t);
          window#set_child (Some (box :> Widget.widget_t));
          ignore
            (button#on_clicked
               ~callback:(fun () ->
                 Eio_gtk.fork ~sw (fun () ->
                     for i = 1 to 20 do
                       Eio.Time.sleep env#clock 0.01;
                       label#set_text (string_of_int i);
                       incr frames
                     done;
                     label_text := label#get_text ();
                     app#quit ()))
               ());
          app#add_window window;
          window#present ();
          ignore
            (Glib.Timeout.add ~ms:50
               ~callback:(fun () ->
                 Gobject.Signal.emit_by_name
                   (Gobject.coerce button#as_button)
                   ~name:"clicked";
                 false)
               ()
              : Glib.Timeout.id)
        in
        ignore (app#on_activate ~callback:activate ());
        Fiber.fork_daemon ~sw (fun () ->
            while true do
              Eio.Time.sleep env#clock 0.01;
              incr background
            done);
        app#run None)
  in
  check int "exit status" 0 status;
  check string "label" "20" !label_text;
  check bool "another fiber ran during Application.run" true (!background >= 10)

(* -- Memory -- *)

let test_stress () =
  Eio_gtk.run (fun env ->
      Switch.run @@ fun sw ->
      let completed = ref 0 in
      let domain_stop = Atomic.make false in
      let allocator =
        Domain.spawn (fun () ->
            while not (Atomic.get domain_stop) do
              ignore (Sys.opaque_identity (List.init 1000 string_of_int))
            done)
      in
      let wanted = 2000 in
      let finished, finish = Promise.create () in
      let forked = ref 0 in
      let callback () =
        incr forked;
        Eio_gtk.fork ~sw (fun () ->
            let text = string_of_int !forked in
            Eio.Time.sleep env#clock 0.001;
            let r, w = Eio_unix.pipe sw in
            Fiber.both
              (fun () ->
                Eio.Flow.copy_string text w;
                Eio.Flow.close w)
              (fun () -> check string "pipe" text (Eio.Flow.read_all r));
            Eio.Flow.close r;
            incr completed;
            if !completed mod 200 = 0 then Gc.compact ();
            if !completed = wanted then Promise.resolve finish ());
        !forked < wanted
      in
      ignore (Glib.Idle.add callback : Glib.Idle.id);
      Promise.await finished;
      Atomic.set domain_stop true;
      Domain.join allocator;
      check int "completed" wanted !completed)

let () =
  let quick name fn = test_case name `Quick fn in
  run "Eio in GTK's domain"
    [
      ( "Scheduler",
        [
          quick "returns the result" test_result;
          quick "timers" test_timers;
          quick "cancellation" test_cancel;
          quick "network, files, processes, threads and domains" test_io;
          quick "another domain wakes a fiber" test_other_domain_wakes;
          quick "OCaml signal handlers" test_ocaml_signal;
        ] );
      ( "Other hosts",
        [
          quick "select" test_select_host;
          quick "a host that stops early" test_host_stops_early;
        ] );
      ( "Callbacks",
        [
          quick "GLib timeouts run while fibers sleep" test_glib_runs_too;
          quick "GLib timeouts run while fibers are busy" test_busy_fibers;
          quick "waiting in a callback raises" test_await_in_callback;
          quick "a callback wakes a fiber" test_wake_from_callback;
          quick "fork in a callback" test_fork_in_callback;
          quick "fork reports failures" test_fork_failure;
        ] );
      ( "Nested loops",
        [
          quick "fibers run in a nested loop" test_nested_loop;
          quick "nested loops end in reverse" test_nested_loops_end_in_reverse;
        ] );
      ("GTK", [ quick "a window in Application.run" test_application ]);
      ("Memory", [ quick "callbacks, fibers and compaction" test_stress ]);
    ]
