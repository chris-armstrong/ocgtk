# ocgtk4 Examples

This directory contains simple example applications demonstrating various ocgtk4 components.

## Building Examples

```bash
# Build all examples
dune build ocgtk/examples/

# Build specific example
dune build ocgtk/examples/counter.exe
```

## Running Examples

```bash
# Run with dune exec
dune exec ocgtk/examples/counter.exe
dune exec ocgtk/examples/settings_panel.exe
dune exec ocgtk/examples/text_editor.exe
dune exec ocgtk/examples/login_form.exe

# Or run the built executable directly
./_build/default/ocgtk/examples/counter.exe
```

## API Pattern

All examples follow the same pattern:

```ocaml
open Ocgtk           (* Short class names: widget, button, box, etc. *)
module Main = Ocgtk.Main

(* Layer 1: create underlying GTK objects *)
let window_obj = Raw.Window.new_ () in
let btn_obj = Raw.Button.new_with_label "Click" in

(* Layer 2: wrap in OO classes for methods and signals *)
let window = new window window_obj in
let btn = new button btn_obj in

(* Type coercion: pass child widgets to parent-typed parameters *)
window#set_child (Some (btn :> widget));

(* Use Layer 2 methods for properties and signals *)
btn#set_label "New Label";
ignore (btn#on_clicked ~callback:(fun () -> print_endline "clicked"));
```

## Examples

### 1. Counter (`counter.ml`)
**Demonstrates:** Button, Label, basic event handling

A simple counter app with increment and reset buttons. Shows basic window creation, button callbacks, and updating labels.

---

### 2. Settings Panel (`settings_panel.ml`)
**Demonstrates:** CheckButton, Radio buttons (CheckButton grouping), ToggleButton, SpinButton

A settings panel showing various input widgets including checkboxes, radio buttons, toggle button, and numeric input.

**Note:** Radio button grouping uses Layer 1 `set_group` since CheckButton grouping requires passing L1 types.

---

### 3. Text Editor (`text_editor.ml`)
**Demonstrates:** TextView, TextBuffer, Entry, ScrolledWindow, Button

A simple text editor with insert and clear functionality. Shows how to use ScrolledWindow for scrollable content, TextBuffer for text manipulation, and Entry with EntryBuffer for text input.

---

### 4. Login Form (`login_form.ml`)
**Demonstrates:** Entry, PasswordEntry, Button, Label with markup

A login form with username/password fields. Shows PasswordEntry with peek icon, Label markup, and form validation. Entry and PasswordEntry expose the `GtkEditable` interface methods (`get_text`, `set_text`) directly via L2 inheritance.

Test credentials: username=`admin`, password=`password`

---

### 5. Counter Simple (`counter_simple.ml`)
**Demonstrates:** Layer 1 API directly (Button, CheckButton, ToggleButton)

A non-GUI binding demo using only Layer 1 functions. Useful for verifying bindings work without a display server.

---

### 6. Demo All (`demo_all.ml`)
**Demonstrates:** Comprehensive feature showcase

Tests nullable parameters, radio button grouping, and both Layer 1 and Layer 2 APIs. Non-GUI demo.

---

### 7. Line Counter (`eio_domains/line_counter.ml`)
**Demonstrates:** GTK and [Eio](https://github.com/ocaml-multicore/eio) in separate domains, with batched messages between them

Counts the lines of every file in a folder. GTK runs in the main domain and Eio reads the files in a second one. `bridge.ml` passes the messages:

- **Few wake-ups.** Messages are collected for 10 ms, or until the queue is full, and then arrive in one callback.
- **Bounded memory.** An Eio fibre that sends faster than GTK can handle has to wait.
- **GTK never waits for Eio.** A callback adds a command to a queue and returns.

Needs OCaml 5 and Eio, and is skipped by `dune build` if Eio isn't installed:

```bash
opam install eio_main
dune exec ocgtk/examples/eio_domains/line_counter.exe
```

---

## Key Features Demonstrated

- **Type coercion** — `(:> widget)` passes any widget subclass to parent-typed methods
- **Nullable parameters** — Constructors like `new_with_label` take `string option`
- **Text widgets** — TextView, TextBuffer, Entry, PasswordEntry
- **Button widgets** — Button, CheckButton, ToggleButton
- **GTK4 radio buttons** — Using CheckButton grouping with `set_group`
- **Event handling** — Button callbacks via `#on_clicked`
- **Layout** — Box (vertical/horizontal), ScrolledWindow

## Notes

- All examples use `Main.init()` for GTK initialization
- `open Ocgtk` provides short class names and the `Raw` module (layer 1)
- Examples follow GTK4 conventions (e.g., CheckButton for radio buttons)

### Calculator AT-SPI E2E Tests

The calculator example includes AT-SPI end-to-end tests (`test_calculator_atspi.py`).
See [docs/code_guidelines/atspi-e2e-testing.md](../../docs/code_guidelines/atspi-e2e-testing.md)
for the AT-SPI testing framework and guidelines.
