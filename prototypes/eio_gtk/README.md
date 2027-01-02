# Prototype: Eio fibers in GTK's domain

`Eio_gtk.run` replaces `Eio_main.run`. Fibers and GTK callbacks then run in the
same domain, and a fiber can use widgets directly. This is an experiment, not
part of any ocgtk package, and only works on Linux.

```ocaml
Eio_gtk.run (fun env ->
    Switch.run @@ fun sw ->
    let app = Application.new_ (Some "org.example") [] in
    let activate () =
      (* ... *)
      let load () =
        Eio_gtk.fork ~sw (fun () ->
            label#set_text (Eio.Path.load Eio.Path.(env#cwd / "notes.txt")))
      in
      ignore (button#on_clicked ~callback:load ())
    in
    ignore (app#on_activate ~callback:activate ());
    app#run None)
```

## How it works

- GLib's loop does all the waiting. Eio's io_uring scheduler is a GLib source:
  GLib polls one file descriptor, which the kernel signals when IO completes.
- `eio_linux/` is a copy of Eio 1.7's io_uring backend (ISC licence).
  `eio_linux.patch` is the difference: a fiber that suspends returns to whoever
  resumed it, so the scheduler can run in short steps. Upstream, it only returns
  when everything has finished.
- The patch adds one module, `Embed`, with three functions: `run`, `step` and
  `fd`. Nothing in it is about GLib. The tests also run Eio inside a `select` loop.
- A GTK callback can't suspend, because effects can't pass through C code.
  `Eio_gtk.fork` starts a fiber from a callback. The fiber starts soon after the
  callback returns.
- Fibers keep running during `Application#run` and other nested loops.

## Limits

- A nested loop only returns after the loops that started inside it.
- A fiber that computes without suspending freezes the window.
- GLib's timers are in whole milliseconds, so short sleeps end up to 1 ms late.
- Fibers have the same GLib priority as drawing (120). At priority 0, busy fibers
  stop drawing completely.
- The ring doesn't use `DEFER_TASKRUN`, which Eio normally does. With it, wake-ups
  from another domain took milliseconds on Linux 6.18.
- macOS and Windows would need the same change in Eio's other backends.

## Running it

Needs `opam install eio_linux` and Linux 5.18 or later. Without Eio, dune skips
this directory.

```bash
xvfb-run dune test prototypes/eio_gtk
xvfb-run dune exec prototypes/eio_gtk/bench/bench.exe -- 120 io-heavy
```
