# Changelog

All notable changes to **ocgtk** are documented here. Entries are grouped by
release; the `0.1~preview*` series is the initial preview track toward a
usable OCaml GTK 4 binding library.

## [Unreleased]

### Breaking: records are modules, not classes

- **Records have no layer 2 class any more.** `Ocgdk.Rgb_a`,
  `Ocgtk.Text_iter`, `Ocgraphene.Rect` and every other record module now has
  a type `t` and functions that take it, and the class types (`rgb_a_t`),
  classes (`rgb_a`) and conversion methods (`as_rgb_a`) are gone. Replace
  `iter#get_line ()` with `Text_iter.get_line iter`, and drop `new rgb_a raw`
  and `rgba#as_rgb_a`, because `Rgb_a.t` and `Raw.Rgb_a.t` are the same type.
  Functions that involve objects, such as `Text_iter.get_buffer`, take and
  return layer 2 objects.
- **Record types are separate from object types.** A record's `t` is a
  `Gobject.record` rather than a `Gobject.obj`, so passing one to a function
  that needs a GObject is a type error. Its tag names the namespace, so
  `Ocgdk.Rectangle.t` and `Ocpango.Rectangle.t` are now different types.
  `Gobject.Value.get_boxed` and `set_boxed` work on `Gobject.record`.

### Breaking: plain data types are OCaml records

- **28 C structs that only hold data are immutable OCaml records**, so their
  fields can be read and built from OCaml: `Gdk.RGBA`, `Gdk.Rectangle`,
  `Graphene.Point`, `Point3D`, `Rect` and `Size`, `Gsk.RoundedRect`,
  `ColorStop` and `Shadow`, `Gtk.Border`, `Requisition` and `PageRange`,
  `Pango.Rectangle`, `Color`, `Matrix` and `LogAttr`, and others. Write
  `rgba.red` to read a field, and `Rgb_a.make ~red ~green ~blue ~alpha` or a
  record literal to build one. A value that doesn't fit its C field raises
  `Invalid_argument`.
- **Functions that change one of these records return the new one.**
  `Pango.Matrix.scale matrix 2.0 2.0` returns the scaled matrix, and
  `Gdk.RGBA.parse "red"` returns an option instead of filling in a record.
- **Graphene initialisers return a new value.** Every `init` function drops its
  first argument, for the types that are still abstract too, and the `alloc`
  functions they needed are gone. Replace `Vec3.init (Vec3.alloc ()) x y z` with
  `Vec3.init x y z`.
- **Properties that hold these records are options**, such as
  `text_tag#foreground_rgba`, because GTK uses `NULL` for "not set". They used
  to raise "unsupported property type".
- **`of_value` and `to_value`** in each of these modules replace
  `Gobject.Value.get_boxed` and `set_boxed`.

### Breaking: array and string lengths are not parameters or results

- **Functions that take an array no longer take its length.** Replace
  `app#run 0 None` with `app#run None`, and
  `drop_target#set_gtypes (Some types) n` with
  `drop_target#set_gtypes (Some types)`. Pass `Array.sub` to give only some of
  the elements.
- **Functions that return an array no longer return its length.**
  `Gtk.PrintSettings.get_page_ranges` returns an array instead of a pair, and
  `Gdk.Display.map_keycode` returns three values instead of four.
- **Functions that take a string no longer take its length.** Replace
  `buffer#set_text text (-1)` with `buffer#set_text text`. This affects 27
  functions of `Gtk.TextBuffer`, `EntryBuffer`, `Editable`, `Builder` and
  `CssProvider`, `Pango.Layout` and others. Pass `String.sub` to give only some
  of the text.

### Breaking: structs with strings and references are OCaml records

- **15 more C structs are immutable OCaml records**: `Gtk.RecentData`,
  `PadActionEntry` and `RequestedSize`, `Gio.FileAttributeInfo` and
  `DBusErrorEntry`, `Pango.Analysis`, and the nine `Pango.Attr*` types such as
  `AttrString` and `AttrColor`. Nothing could make one before, so functions such
  as `Gtk.RecentManager.add_full` could not be called. A field that can be
  `NULL` is an option, and `make` lets you leave it out.
- **`Pango.Attribute.as_string`, `as_int`, `as_color` and the other six
  conversions return these records**, and so does
  `Gio.FileAttributeInfoList.lookup`. They used to return a pointer into the
  original, which was freed twice. `lookup` raises `Failure` when the list has
  no such attribute.

### Added

- **The fields of boxed and reference counted records can be read**, with a
  function named after each field: `Gio.DBusNodeInfo` and the six other D-Bus
  introspection types, `Gio.FileAttributeInfoList`, `Pango.LayoutLine`,
  `Attribute`, `Item`, `GlyphItem` and `GlyphString`, and `Gtk.TreeIter`.
- **Four Pango records can be changed**: `Attribute`, `Item`, `GlyphItem` and
  `GlyphString` have `set_` functions, `update` and `copy`. An attribute can now
  be given the range of text it applies to. `GlyphItem.make` builds a glyph
  item, which nothing could do before.
- Layer 2 methods for functions that return an array and its length, such as
  `print_settings#get_page_ranges ()`, `drop_target#get_gtypes ()` and
  `text_child_anchor#get_widgets ()`.
- Signals that pass a plain data type: `Gtk.ColorChooser::color-activated`,
  `Gtk.CellArea::add-editable` and `Gtk.Overlay::get-child-position`. The
  handler of the last one returns the child's rectangle, or `None` to leave it
  to GTK.

### Fixed: threads and domains next to the main loop

- **Other OCaml threads and domains run while the main loop waits for events.**
  Threads could not run at all, and domains stopped at their next garbage
  collection. A timeout that calls `Thread.yield` is no longer needed. Use a
  domain for long computations, because a busy thread in GTK's domain slows the
  UI down.
- **An exception in a timeout or idle callback is logged, and the callback is
  removed.** It used to leave the main loop, and GLib's state was wrong after
  that. Catch the exception and call `Main.quit` if it has to end the loop.
- **Running the main loop on a second thread raises `Failure`.** The program used
  to hang. The second thread waits for up to a second first, in case the other
  one only uses the loop for a moment.
- OCaml handlers for Unix signals run while the main loop waits. They used to wait
  for the next callback. An exception in one is logged.

### Fixed: errors in main loop functions

- **A busy main loop lets other threads and domains run.** An idle callback that
  always returns `true` could stop them, and delay OCaml signal handlers, until
  it was removed.
- **`Glib.Timeout.add` raises `Invalid_argument` for an interval that doesn't fit
  a C `unsigned int`.** A negative one never ran, and one over 49 days wrapped to
  a short interval.
- **`Glib.Main.quit` after `Glib.Main.destroy` is safe.** It used freed memory, and
  so did a second `destroy`. `Glib.Main.run` raises `Invalid_argument` for a
  destroyed loop. The garbage collector now frees loops that aren't destroyed.
- Two domains that call `Ocgtk.Main.main` for the first time at once no longer
  make `Ocgtk.Main.quit` stop the wrong loop.
- An exception from a Unix signal handler is less likely to remove a timeout. It
  still does if the signal arrives while the callback runs.

### Fixed: arrays of floats

- **`float array` arguments and results are read and built as OCaml stores
  them.** Functions such as `Graphene.Vec4.to_float`, `init_from_float` and
  `Gsk.Stroke.set_dash` treated the floats as pointers, which crashed or gave
  wrong numbers.

### Fixed: lists and array lengths

- **Lists that C returns as a `GSList` are in order.** They were reversed, so
  `Pango.Layout.get_lines` gave the last line first. This affects 12 functions,
  including `Gtk.SizeGroup.get_widgets`, `Gtk.TextIter.get_tags` and
  `Gdk.FileList.get_files`. Remove any `List.rev` that made up for it.
- **A count larger than its array can't make C read past the end** any more, as
  in `Gtk.PadController.set_action_entries`, because the stub passes the length
  of the OCaml array.
- `Gtk.ListStore` and `Gtk.TreeStore` functions that take an array of columns and
  one of values raise `Invalid_argument` when the lengths differ.
- **An array that C expects to have a fixed size must have that size**, or the
  call raises `Invalid_argument`. C read past the end of a shorter one, in
  functions such as `Gtk.Snapshot.append_border` and
  `Graphene.Matrix.init_from_float`. A longer one is also refused: pass
  `Array.sub`.
- `Pango.LayoutLine.get_x_ranges` returns both ends of every range. It left out
  the second half of the array.
- `Gtk.ColorChooser.add_palette` uses its `colors_per_line` argument, instead of
  the number of colours.
- `Pango.GlyphItemIter` is gone. Nothing returned one, so it could not be used.
- `Gtk.AccessibleList.new_from_array` is gone. GTK refuses every array that isn't
  empty, so using the result crashed. Use `new_from_list`.

### Fixed: records that C could not create

- **Using a record whose constructor failed raises `Failure`.** It crashed the
  program, as after `Gtk.TreePath.new_from_string "x"`.

### Fixed: record ownership

- **Records are copied or taken over according to their GIR annotations.**
  Stubs used to take ownership of records that GTK still owned, and to share
  ones that GTK had taken over. This crashed or returned overwritten values
  for records returned through out parameters (`Graphene.Rect.get_center`),
  borrowed lists and arrays (`Pango.Layout.get_lines`,
  `Gtk.PrintSettings.get_page_ranges`), and calls that consume a record
  (`Gsk.Transform.translate`, `Pango.AttrList.insert`). Record constructors
  such as `Gtk.Border.new_` leaked what they allocated.
- **Objects in borrowed lists and arrays are referenced**, so collecting the
  result of `Pango.Context.list_families` or `Gtk.Application.get_windows` no
  longer releases objects that GTK still uses.
- **Programs link against older libraries** when they use a module with a
  function of six or more arguments that the installed library lacks, such as
  `Gsk.Transform.matrix_2d` before GTK 4.20.

### Fixed: signals and results that didn't work

- **Handlers of signals that GLib emits on its own threads run in the main
  loop.** The program aborted when such a signal had a handler, for example
  `Gio.DebugControllerDBus.on_authorize` or
  `Gio.DBusInterfaceSkeleton.on_g_authorize_method`. This needs OCaml 5. A
  handler that blocks also blocks the main loop, although GIO's documentation
  says that it may.
- **`Gtk.EventControllerLegacy.on_event` and `Gdk.Surface.on_event` call their
  handler.** They logged an exception instead.
- **`Gtk.PrintOperation.get_error` returns the error.** Using its result
  crashed.

### Fixed: errors, bytes and missing arrays

- **An error given to C is copied.** `Gio.Task.return_error`,
  `Gtk.MediaStream.gerror` and `return_error` in `Gdk.ContentSerializer` and
  `Gdk.ContentDeserializer` freed it twice.
- **An error returned by a function is freed.** Every failed call leaked one.
- **`GLib.Bytes` are referenced according to their GIR annotations.**
  `Gtk.Snapshot.push_gl_shader`, `Gio.BytesIcon.get_bytes` and
  `Gsk.GLShader.get_source`, among others, released bytes that C still used.
- **An array that C doesn't return is empty.** `Gdk.Event.get_axes` crashed for
  events without axes, as did functions that return an array of strings, such as
  `Gio.ProxyResolver.lookup`, when they failed.
- **`Gtk.DropTargetAsync.get_formats` copies the formats**, which the drop
  target still uses.

### Added: signals that pass iterators

- **Signals that pass a `Gtk.TextIter`, `Gtk.TreeIter` or `Gtk.TreePath` are now
  available**, such as `Text_buffer.on_insert_text`,
  `Text_view.on_extend_selection` and `Tree_model.on_row_changed`.
- **Iterators in a handler are only valid until the handler returns.** The
  handler works on GTK's own iterator rather than a copy, so GTK sees any change
  the handler makes to it. Using the iterator after the handler has returned
  raises `Failure`.
- **`Text_iter.copy` and `Tree_iter.copy`** make a copy that can be used after
  the handler has returned.
- **`Gobject.Closure.borrow_record`** gives access to GTK's own record in a
  handler that you write with `Gobject.Closure.create`.

### Fixed: Pango iterators and lines

- **`Pango.Attr_iterator` and `Pango.Script_iter` have their own copy of what
  they iterate over.** They used to crash or give wrong results once the
  attribute list or the string was collected, and an attribute iterator also when
  its list was changed.
- **A `Pango.Layout_line` keeps its layout alive.** `index_to_x` crashed if the
  layout had been collected.
- **`Pango.Layout_line` functions that need the layout raise `Invalid_argument`
  once the layout has changed**, for example after `Layout.set_text`. They used
  to crash or return garbage. Get the line again after a change.

### Fixed: object lifetimes

- **Objects that aren't widgets no longer leak.** Constructors of buffers,
  models, filters, controllers and other objects without a floating reference
  took one reference too many, so these objects were never freed. An object is
  now freed once neither OCaml nor C has a reference to it, and its signal
  handlers are disconnected at that point. If GTK doesn't keep a reference to an
  object, your program must keep the OCaml value for as long as it needs the
  object. Examples are a `Gio.Settings` whose signals you handle, and an open
  `File_chooser_native`.
- **Passing an object to a C function that takes ownership of it is safe.**
  Examples are `Widget.add_controller`, `Single_selection.new_` and
  `Multi_filter.append`. The stubs gave C the reference that belonged to the
  OCaml value, so the object could be freed while OCaml still used it. The leak
  above hid this. C now gets a new reference.
- **A `Gtk.Text_iter` keeps its buffer alive.** Using an iterator after its
  `Text_view` or `Text_buffer` was garbage collected used to read freed memory.
- **`Gtk.Expression`, `Gsk.Render_node` and `Gdk.Event` values are freed.** These
  types aren't GObjects, but the stubs called GObject functions on them. Each
  value logged a critical warning and was never freed.
- **Functions that return an optional object as a `gpointer` now return an OCaml
  option**, as their type says. `List_item.get_item`,
  `Single_selection.get_selected_item`, `Drop_down.get_selected_item` and similar
  functions returned the object without `Some`. `Expression.evaluate`,
  `Expression.bind` and `Constraint.new_`, which take such an object as an
  argument, crashed.

### Fixed: signal handlers during garbage collection

- **Garbage collecting an object that has a signal handler no longer crashes the
  program.** An example is a widget with an `on_destroy` handler. The object was
  freed during the collection, so its handler ran at a point where OCaml code
  isn't allowed to run. The object is now freed shortly after the collection, the
  next time the main loop runs. A program without a main loop frees it at the
  end of a later major collection.
- **Widgets are always freed on the thread that uses GTK**, whichever domain that
  is. In a program with several domains, any domain could free an object while GTK
  was using it, which corrupted memory. `Gobject.release_on_this_thread` chooses
  the thread for a program that doesn't call `Main.init` or run a main loop.
- **`Gobject.release_collected` is new.** It immediately frees the objects that
  are waiting to be freed.

### Removed

- `Gio.DBusInterfaceSkeleton.get_vtable`, which returns a pointer into another
  record that cannot be copied safely.
- `Pango.Attribute.destroy` and `Pango.AttrIterator.destroy`. The garbage
  collector frees these, so calling them freed the memory twice.
- All `ref` and `unref` functions, such as `Gtk.Bitset.ref` and
  `Gtk.Expression.unref`. In C, you call these to say when you start and stop
  using an object. In OCaml you don't have to. An object stays in memory for as
  long as you use it, and the garbage collector cleans up afterwards. To update
  your code:
  - Replace `ref x` with `x`.
  - Delete calls to `unref`.

## [0.1~preview3] — 2026-10-30

### Breaking: one package per library

- **One opam package per namespace** — `occairo`, `ocgio`, `ocgraphene`,
  `ocgdkpixbuf`, `ocpango`, `ocpangocairo`, `ocgdk`, `ocgsk` and `ocgtk`,
  each in its own top-level directory and declared in the root
  `dune-project`. **`ocgtk` is now Gtk only**; in `0.1~preview2` it was the
  umbrella for every library, and the umbrella `Ocgtk` module and the
  `ocgtk.<ns>` sub-libraries are gone.
- **Flat module paths** — `Ocgtk_gio.Gio.File` is now `Ocgio.File`; layer 1
  (`Ocgtk_gio.Gio.Wrappers.File`) is `Ocgio.Raw.File`; enums
  (`Ocgtk_gio.Gio_enums`) are `Ocgio.Enums`; constants are
  `Ocgio.Constants`. Layer 2 modules lose their `G` prefix
  (`GButton` is `Ocgtk.Button`), and `GMain` and `GVersion` are
  `Ocgtk.Main` and `Ocgtk.Version`.
- **Three libraries per package** — `<pkg>.enums`, `<pkg>.raw` and `<pkg>`;
  users depend on `<pkg>` alone. The raw libraries install their C headers
  (`gio_decls.h`, ...), so C stubs include them without a directory.
- **Tests** live in each package's `tests/` directory, and run only for that
  package under `opam install --with-test`.

### API documentation

The generated bindings now carry the upstream GTK documentation, and
`dune build @doc` produces browsable odoc HTML for every package.

- **Upstream docs in every binding** — the documentation in each library's
  GObject Introspection (GIR) file is translated from its markdown dialect
  to odoc markup and emitted on modules, classes, methods, constructors,
  signals, properties, enums and constants, in both the low-level
  `Oc<ns>.Raw` modules and the object-oriented modules.
- **Rewritten for OCaml** — C idioms are replaced with their OCaml forms
  (`%TRUE` is `true`, `%NULL` is `None`, `gboolean` is `bool`), and
  sentences telling the caller to free or unref a value are removed, since
  the garbage collector owns every value.
- **Cross-references link** — references to other types, methods, signals,
  properties, enum values and constants (written as gi-docgen links, gtk-doc
  `#Type`/`%CONSTANT` sigils or C function names) link to the generated
  OCaml item, across packages. References to anything not generated, such
  as GLib or GObject, stay as code. odoc 3.2 does not resolve links in the
  docs of class methods, so the references there also stay as code.
- **Class pages** — each class module starts with a short guide to the
  page, its class type lists its parent class and interfaces and groups its
  members under Signals, Methods, Properties and Conversions, and every
  class has a Constructors section that says why when there are none.
  Undocumented constructors and properties get a generated description with
  a link to the upstream C documentation.
- **Index and conventions pages** — each package has an index page and a
  list of its modules, and a conventions page explains the two binding
  layers, naming, type mappings, signals and properties.

### Packaging

- **ocglib** — the GLib/GObject runtime (`Gobject`, `Gvariant`, `GError`,
  …) is a separate opam package and wrapped library, `ocglib`, that needs
  only GLib's development files, not GTK's. Every other package depends on
  it; its modules are `Ocglib.Gobject` and so on.
- **New conf packages** — `conf-cairo-gobject`, `conf-pangocairo`,
  `conf-gdk-pixbuf-2` and `conf-graphene-1` install each library's
  development files through depexts. `conf-cairo-gobject` exists because
  `conf-cairo` does not install `cairo-gobject` on Fedora and CentOS.

### Platforms

- **Windows unsupported** — MSYS2 deprecated its MINGW64 environment and no
  longer ships GTK 4 there, and opam cannot yet build OCaml in the UCRT64
  environment that does. The packages require the new `conf-gtk4` 3, which
  is not available on Windows, and the Windows release check is disabled
  until opam supports UCRT64.
- **Release checks** now cover Ubuntu 22.04, 24.04, 26.04 and 26.10, Debian
  12 and 13, Fedora 43 and 44, CentOS Stream 9 and 10, openSUSE Leap 16.0
  and Tumbleweed, Alpine 3.24, Arch Linux and macOS (Homebrew). Ubuntu
  25.04, Fedora 40 and openSUSE Leap 15.6 (all end of life) are dropped.
- **conf-gtk4 3** — drops the MSYS2 depext and is unavailable on win32;
  the published `conf-gtk4` 2 is unchanged.
- **OCaml versions** — CI builds with OCaml 5.5, and the release checks add
  a job that installs every package on OCaml 4.14, the oldest the packages
  accept.

[0.1~preview3]: https://github.com/chris-armstrong/ocgtk/releases/tag/v0.1-preview3

## [0.1~preview2] — 2026-06-24

Completes **Milestone 2 (signal handling with parameters)** and brings broad
ownership/memory-safety hardening across the generated bindings.

### Features

- **Signal handling with parameters** — Layer 1 free functions plus Layer 2
  method forwarders for signals carrying primitive, enum, bitfield, and
  GObject class/interface parameters; boolean return values supported.
  Approximately 225 of 346 GTK signals are now generated.
- **GValue marshalling** — new generic C wrappers for `int64`, `variant`,
  `enum`, `flags`, and `boxed` GValues, plus pure-OCaml enum/bitfield decoders
  emitted into per-namespace `<ns>_enums.ml` modules.
- **GLib.Error mapping** — `GError.t` reimplemented as a custom block exposing
  a `GLib.Error` type; GError-returning methods now surface errors as OCaml
  exceptions/Results.
- **GObject identity** — pointer-identity equality, hashing, and a
  `Gobject.same` primitive.
- **Boxed record ownership** — GType-aware record finalizers dispatching
  `g_boxed_free`, a runtime value-kinds registry for discriminating FFI
  blocks, and suppression of redundant `_copy`/`_free`/`_unref` methods on
  record entities.
- **Nullable handling** — nullable length-linked array out-parameters wrapped
  in `option`; nullable GObject signal parameters emit `option` types.

### Generator (gir_gen)

- Split into a **standalone dune project**; no longer a runtime or build-time
  dependency of `ocgtk` (bindings ship pre-generated).
- Signal generation rewritten as a pure-data API: per-layer signal callback
  types with L2 wrapping of GObject params/returns; class-generation type
  resolution simplified; cyclic dependency edges absorbed via existing SCC algorithm.
- Consolidated copy/free/unref filtering and replaced ad-hoc record-kind
  booleans with a required `entity_kind` ADT.

### Infrastructure

- **Signal-corpus regression baselines** — coverage computation and baseline
  snapshots across all seven non-Cairo namespaces.
- **conf-gtk4** — simplified to MSYS2-native `depexts`, removed cross-compile
  `host-arch`/`conf-mingw` dependencies, and added an `available` constraint;
  Windows builds validated via setup-ocaml MSYS2 environment.
- Broad test-suite remediation (split `test_gir_gen` stanzas, migrated legacy
  helpers to a shared type factory, disabled-platform cleanup).

### Limitations carried forward

Signals with boxed record parameters (TextIter, RGBA, …), GArray, or callback
parameters are still skipped (~121 GTK signals). No callback parameter
marshalling; no generated API documentation.

[0.1~preview2]: https://github.com/chris-armstrong/ocgtk/releases/tag/v0.1-preview2

## [0.1~preview1] — 2026-04-15

Completes **Milestone 1 (cross-namespace type resolution)** and delivers
initial class-based APIs, interface support, and core GLib/GObject type
mappings, plus full multi-distro CI.

### Features

- **9 generated namespace libraries** — Cairo, Gio, Gdk, Graphene, GdkPixbuf,
  Pango, PangoCairo, Gsk, Gtk, with ~4,952 generated methods total.
- **Cross-namespace type resolution** — per-namespace reference files plus
  `<ns>_decls.h` headers; cross-namespace enums, bitfields, and class
  references resolved at codegen time.
- **Layer 1 / Layer 2 APIs** — module-based L1 and class-based L2; a
  contravariant `Gobject.obj` enabling safe `:>` upcasts.
- **GList / GSList** — list iterators for primitive, record, class, and
  interface element types.
- **Interface support** — L2 class types with inherited interface methods;
  interface-typed method parameters and returns; cross-namespace
  `implements` detection.
- **Throwing constructors** — Result-returning constructors for fallible
  GObject construction.
- **Type mappings** — `GLib.Bytes`, `GVariant` / `GVariantType`,
  `GObject.Object` / `InitiallyUnowned`, bounded integer wrappers (e.g.
  `Gsize`, `UInt64`), and GLib/GObject primitive integer types.
- **Override system** — extensible GIR overrides with cross-namespace version
  guards; GTK and Pango compile-time/runtime versions exposed to OCaml.

### Infrastructure

- **Release-verification CI** — build + test matrix across Ubuntu 22.04 /
  24.04, Debian 12, Fedora 40/43, CentOS Stream 9, openSUSE Leap 15.6, macOS:
  triggered on `v*` tags.
- Added `integers` (≥ 0.8.0) and `dune-configurator` dependencies;
  `conf-gtk4` `depexts` for Debian/Fedora/CentOS/openSUSE/Arch/Alpine/macOS/
  MSYS2/FreeBSD.
- Calculator and form-example applications demonstrating cross-namespace usage
  and signals.

[0.1~preview1]: https://github.com/chris-armstrong/ocgtk/releases/tag/v0.1-preview1
