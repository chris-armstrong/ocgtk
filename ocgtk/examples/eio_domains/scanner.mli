(** Counts the lines of every file in a folder, as an Eio service.

    {!serve} runs in the Eio domain. It takes commands from GTK and reports what
    it finds as events, through a {!Bridge}. It knows nothing about widgets. *)

type command =
  | Scan of string  (** Scan this folder. Stops the scan that is running. *)
  | Cancel
  | Quit  (** Return from {!serve}. *)

type event =
  | Started of string
  | Counted of { path : string; lines : int; bytes : int }
  | Skipped of { path : string; reason : string }
  | Finished
  | Cancelled

val serve :
  fs:_ Eio.Path.t ->
  commands:command Bridge.To_eio.t ->
  events:event Bridge.To_ui.t ->
  unit
(** Runs until it gets [Quit]. It returns then even if GTK no longer takes
    events. *)
