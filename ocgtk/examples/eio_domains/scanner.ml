open Eio.Std

type command = Scan of string | Cancel | Quit

type event =
  | Started of string
  | Counted of { path : string; lines : int; bytes : int }
  | Skipped of { path : string; reason : string }
  | Finished
  | Cancelled

let max_open_files = 32
let chunk_size = 16384

let count_newlines chunk =
  let count = ref 0 in
  for i = 0 to Cstruct.length chunk - 1 do
    if Char.equal (Cstruct.get_char chunk i) '\n' then incr count
  done;
  !count

let count_file path =
  Eio.Path.with_open_in path @@ fun file ->
  let buffer = Cstruct.create chunk_size in
  let rec read ~lines ~bytes =
    match Eio.Flow.single_read file buffer with
    | length ->
        let chunk = Cstruct.sub buffer 0 length in
        read ~lines:(lines + count_newlines chunk) ~bytes:(bytes + length)
    | exception End_of_file ->
        Counted { path = Eio.Path.native_exn path; lines; bytes }
  in
  read ~lines:0 ~bytes:0

(* Sends [Skipped] if [f] can't read [path]. *)
let or_skip ~events path f =
  try f ()
  with Eio.Io _ as error ->
    let reason = Fmt.str "%a" Eio.Exn.pp error in
    Bridge.To_ui.send events
      (Skipped { path = Eio.Path.native_exn path; reason })

let rec scan ~events folder =
  or_skip ~events folder @@ fun () ->
  let entries =
    Eio.Path.read_dir folder
    |> List.map (fun name ->
        let path = Eio.Path.(folder / name) in
        (path, Eio.Path.kind ~follow:false path))
  in
  let count (path, kind) =
    match kind with
    | `Regular_file ->
        or_skip ~events path (fun () ->
            Bridge.To_ui.send events (count_file path))
    | `Directory | `Symbolic_link | `Fifo | `Socket | `Block_device
    | `Character_special | `Unknown | `Not_found ->
        ()
  in
  Fiber.List.iter ~max_fibers:max_open_files count entries;
  entries
  |> List.iter (function path, `Directory -> scan ~events path | _, _ -> ())

(* A later command replaces the ones before it. *)
let rec next_command commands =
  let newest_first = List.rev (Bridge.To_eio.take_all commands) in
  match newest_first with
  | command :: _ -> command
  | [] -> next_command commands

let serve ~fs ~commands ~events =
  let send = Bridge.To_ui.send events in
  (* Every [send] has to be in [job], which the next command cancels. Otherwise a
     full queue could stop [Quit] from being read. *)
  let run_until_next_command job =
    Fiber.first
      (fun () ->
        job ();
        Fiber.await_cancel ())
      (fun () -> next_command commands)
  in
  let rec handle = function
    | Quit -> ()
    | Cancel -> handle (run_until_next_command (fun () -> send Cancelled))
    | Scan folder ->
        handle
          (run_until_next_command (fun () ->
               send (Started folder);
               scan ~events Eio.Path.(fs / folder);
               send Finished))
  in
  handle (next_command commands)
