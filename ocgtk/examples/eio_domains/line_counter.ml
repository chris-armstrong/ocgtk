(* Counts the lines of every file in a folder.
   Demonstrates: GTK in the main domain, Eio in a second one, and passing
   messages between them in batches (see bridge.mli). *)

open Ocgtk
open Eio_domains

let queue_capacity = 1024

type progress = {
  status : string;
  is_scanning : bool;
  files : int;
  lines : int;
  bytes : int;
  skipped : int;
  latest : string;
  events : int;
  updates : int;
}

let idle =
  {
    status = "Ready";
    is_scanning = false;
    files = 0;
    lines = 0;
    bytes = 0;
    skipped = 0;
    latest = "";
    events = 0;
    updates = 0;
  }

let apply progress (event : Scanner.event) =
  let progress = { progress with events = progress.events + 1 } in
  match event with
  | Started folder ->
      {
        idle with
        status = "Scanning " ^ folder;
        is_scanning = true;
        events = 1;
      }
  | Counted { path; lines; bytes } ->
      {
        progress with
        files = progress.files + 1;
        lines = progress.lines + lines;
        bytes = progress.bytes + bytes;
        latest = path;
      }
  | Skipped { path; reason } ->
      {
        progress with
        skipped = progress.skipped + 1;
        latest = Printf.sprintf "%s: %s" path reason;
      }
  | Finished -> { progress with status = "Finished"; is_scanning = false }
  | Cancelled -> { progress with status = "Cancelled"; is_scanning = false }

(* File names can hold any bytes, but GTK only accepts UTF-8. *)
let to_utf8 text =
  if String.is_valid_utf_8 text then text else String.escaped text

let describe progress =
  Printf.sprintf
    "%s\n\
     %d files, %d lines, %d bytes, %d skipped\n\
     %d messages in %d window updates\n\
     %s"
    progress.status progress.files progress.lines progress.bytes
    progress.skipped progress.events progress.updates progress.latest
  |> to_utf8

type view = { label : Label.label_t; cancel : Button.button_t }

let render view progress =
  view.label#set_text (describe progress);
  view.cancel#set_sensitive progress.is_scanning

let build_window app ~send =
  let window = Window.new_ () in
  window#set_title (Some "Line counter");
  window#set_default_size 640 200;
  app#add_window window;

  let folder = Entry.new_ () in
  folder#set_text (Sys.getcwd ());
  folder#set_hexpand true;
  let scan = Button.new_with_label "Scan" in
  let cancel = Button.new_with_label "Cancel" in
  let start () = send (Scanner.Scan (folder#get_text ())) in
  ignore (folder#on_activate ~callback:start ());
  ignore (scan#on_clicked ~callback:start ());
  ignore (cancel#on_clicked ~callback:(fun () -> send Scanner.Cancel) ());

  let controls = Box.new_ `HORIZONTAL 8 in
  controls#append (folder :> Widget.widget_t);
  controls#append (scan :> Widget.widget_t);
  controls#append (cancel :> Widget.widget_t);

  let label = Label.new_ None in
  label#set_xalign 0.0;
  label#set_ellipsize `MIDDLE;

  let content = Box.new_ `VERTICAL 12 in
  content#set_margin_top 12;
  content#set_margin_bottom 12;
  content#set_margin_start 12;
  content#set_margin_end 12;
  content#append (controls :> Widget.widget_t);
  content#append (label :> Widget.widget_t);
  window#set_child (Some (content :> Widget.widget_t));
  window#present ();
  { label; cancel }

let () =
  let view = ref None in
  let progress = ref idle in
  let update_window batch =
    let updated = List.fold_left apply !progress batch in
    progress := { updated with updates = updated.updates + 1 };
    !view |> Option.iter (fun view -> render view !progress)
  in
  let events =
    Bridge.To_ui.create ~capacity:queue_capacity ~on_batch:update_window
  in
  let commands = Bridge.To_eio.create () in
  let io =
    Domain.spawn (fun () ->
        Eio_main.run (fun env ->
            Scanner.serve ~fs:(Eio.Stdenv.fs env) ~commands ~events))
  in
  let app =
    Application.new_ (Some "org.ocgtk.LineCounter") [ `DEFAULT_FLAGS ]
  in
  let activate () =
    if Option.is_none !view then begin
      let built = build_window app ~send:(Bridge.To_eio.send commands) in
      render built !progress;
      view := Some built
    end
  in
  ignore (app#on_activate ~callback:activate ());
  let status = app#run None in
  Bridge.To_eio.send commands Scanner.Quit;
  Domain.join io;
  exit status
