# Special-Case Generation

Most GIR methods map straightforwardly — a `gint` parameter becomes an `int` in
OCaml, a `gboolean` return becomes `bool`. This document covers the patterns that
require non-trivial generated code: arrays, GList/GSList, nullable parameters,
out parameters, enums and bitfields, and version guards. It also lists the patterns
that are intentionally skipped.

---

## Arrays

GIR describes arrays in several different ways. The generator handles five forms,
all via `c_stub_array_conv.ml`.

### Zero-terminated arrays

Arrays whose end is marked by a sentinel value (typically `NULL` for pointer
arrays, `{0}` for struct arrays). These appear in GIR as:

```xml
<array zero-terminated="1" c:type="const char**">
  <type name="utf8"/>
</array>
```

The generated C stub allocates an array one element larger than the OCaml array
length, fills it via a loop, and places the sentinel in the last slot:

```c
int n_items = Wosize_val(ml_items);
const char** c_items = (const char**)g_malloc(sizeof(const char*) * (n_items + 1));
for (int i = 0; i < n_items; i++) {
    c_items[i] = String_val(Field(ml_items, i));
}
c_items[n_items] = NULL;
```

On return, a zero-terminated C array is read back by counting to the sentinel and
building an OCaml array of the same length.

### Length-based arrays

Arrays accompanied by a separate length parameter, the most common form in GLib:

```xml
<parameter name="types" c:type="GType*">
  <array length="1"><type name="GType"/></array>
</parameter>
<parameter name="n_types" c:type="gsize"/>
```

The `length="1"` attribute is an index into the parameter list (0-based), not a
name. The length parameter is **not in the OCaml signature** — the C stub derives it from
the OCaml array, so C can't read past the end:

```c
/* OCaml sees: val set_gtypes : t -> int array -> unit */
int n_types = Wosize_val(ml_types);
GType* c_types = ...;
gtk_drop_target_set_gtypes(self, c_types, n_types);
```

`c_stub_lengths.ml` finds the length parameters of methods and constructors.
When several arrays share one, the stub raises `Invalid_argument` if their lengths
differ. A length that C gives back, for a returned array or one in an out
parameter, is only used to build the OCaml array and is not part of the result.

`length_parameter.ml` decides which parameters are lengths, from the `length`
attribute of the array.

GIR has no such attribute for the length of a string, and can't say that the length
counts something other than elements. The override file does, on a method or a
constructor:

```scheme
(class TextBuffer
  (method set_text (parameter len (length_of text))))        ; bytes
(class EntryBuffer
  (method set_text (parameter n_chars (characters_of chars)))) ; characters
(record LayoutLine
  (method get_x_ranges (parameter ranges (elements_per_length 2))))
```

### Fixed-size arrays

Arrays whose size is part of the C function's contract, with no length parameter:

```xml
<parameter name="border_width">
  <array zero-terminated="0" c:type="const float*" fixed-size="4">
    <type name="gfloat"/>
  </array>
</parameter>
```

C always reads that many elements, so the stub raises `Invalid_argument` for an
array of any other length, before it allocates anything:

```c
ml_check_array_length(arg2, 4, "gtk_snapshot_append_border.border_width");
```

### GPtrArray

GLib's `GPtrArray` is a pointer-based dynamic array:

```xml
<array c:type="GPtrArray*">
  <type name="Widget"/>
</array>
```

The generator detects `GPtrArray*` as the `c_type` and emits conversion code using
`g_ptr_array_sized_new` on input and element-by-element extraction on output.

### Out-parameter arrays

Arrays returned through pointer-to-pointer out parameters:

```xml
<parameter name="result" direction="out">
  <array c:type="Widget**" length="0">
    <type name="Widget"/>
  </array>
</parameter>
```

The generated code allocates a local pointer, passes its address to the C function,
then reads back the result array using the companion length.

---

## GList and GSList

GLib's list types, `GList*` (doubly linked) and `GSList*` (singly linked), are
represented in GIR as:

```xml
<type name="GLib.List">
  <type name="Widget"/>
</type>
```

`c_stub_list_conv.ml` generates a call to a macro from `ocglib/wrappers.h`, with
an expression that converts one element:

```c
CAMLlocal3(result, item, cell);
GList* c_result = gtk_widget_list_mnemonic_labels(GtkWidget_val(self));
Val_GList_with(c_result, result, item, cell, Val_GtkWidget(ml_object_ref((gpointer)_tmp->data)));
g_list_free(c_result);
```

### List order

The head of the C list is the head of the OCaml list, for both types and in both
directions. The element type makes no difference, because the macros do the
walking.

| Direction | How the order is kept |
|-----------|-----------------------|
| `GList` to OCaml | Walks from the tail through `->prev`, adding each cell at the head |
| `GSList` to OCaml | Has no `->prev`, so it walks from the head and links each cell after the last one |
| OCaml to `GList` or `GSList` | Prepends each element, then reverses once |

`Val_GSList_with` used to add each cell at the head while it walked from the
head, so every `GSList` result was reversed.

A list that looks backwards isn't always a bug. `gtk_size_group_get_widgets`
gives the widget added last first, and the binding keeps that order.
`ocgtk/tests/test_list_order.ml` therefore compares the converters with C code
that follows `->next`, not with the order in which the test added the elements.

The element type must be resolvable via `type_mappings`. Lists whose element type
is an interface are currently skipped (see [ROADMAP.md](../ROADMAP.md)).

---

## Nullable Parameters and Returns

GIR marks nullable types with `nullable="1"`:

```xml
<parameter name="child" nullable="1">
  <type name="Widget"/>
</parameter>
```

Nullable parameters become `option` in OCaml. The C stub checks for `None` and
passes `NULL`:

```c
GtkWidget *c_child = Is_none(ml_child) ? NULL
                   : GtkWidget_val(Field(ml_child, 0));
gtk_expander_set_child(self, c_child);
```

Nullable returns use `Option.map` or `Val_some` / `Val_none`:

```c
GtkWidget *result = gtk_expander_get_child(self);
CAMLreturn(result == NULL ? Val_none : Val_some(Val_GtkWidget(result)));
```

---

## Out Parameters

GIR parameters with `direction="out"` carry data back from the C function to the
caller. `c_stub_method_out.ml` handles these.

**Simple scalar out parameter**: a local variable is allocated and its address
passed to the C function; the value is returned from OCaml as an extra return:

```c
gboolean c_out_writable;
gtk_text_iter_get_attributes(self, attrs_val, &c_out_writable);
CAMLreturn(Val_bool(c_out_writable));
```

**Struct out parameter**: structs are allocated on the stack; the C function fills
them. The conversion function receives the struct by pointer:

```c
GdkRectangle out_rect = {0};
gdk_monitor_get_geometry(self, &out_rect);
CAMLreturn(GdkRectangle_copy_to_ml(&out_rect));
```

`<Struct>_copy_to_ml` copies the struct, so the returned value is not a pointer to
the stack-allocated local. See
[Record ownership](./FFI_GUIDELINES.md#record-ownership) for the other converters.

When a method has both a primary return value and out parameters, both are returned
as a tuple.

---

## Enums and Bitfields

`enum_code.ml` generates a single `oc<ns>_enums.mli` file per namespace containing
the OCaml types for all enums and bitfields. It is the only module of the
`oc<ns>.enums` library, and the main library re-exports it as `Oc<ns>.Enums`.

**Enums** become polymorphic variant types with integer converters:

```ocaml
(* ocgtk_enums.mli — generated excerpt *)
type orientation = [`HORIZONTAL | `VERTICAL]
val orientation_of_int : int -> orientation
val orientation_to_int : orientation -> int
```

The C stubs use `Val_int` / `Int_val` for enum values (they are small integers).
The generated `*_of_int` function maps the C integer to the variant; `*_to_int`
maps back.

**Bitfields** follow the same pattern but the `_of_int` converter combines multiple
set bits via a flags list or variant OR (depending on the bitfield definition in
GIR).

Generated code refers to enums by library: Layer 1 (in the raw library) writes
`Ocgtk_enums.orientation` and `Ocgdk_enums.modifiertype`; Layer 2 writes
`Enums.orientation` for its own namespace and `Ocgdk.Enums.modifiertype` for
another.

---

## Version Guards

GTK4 adds new API in every minor version. Methods and enum members added in a
specific version get wrapped in version-guard macros so the generated code compiles
against older GTK versions.

Guards appear at two granularities:

**Entity-level**: the entire C stub (or OCaml declaration) is wrapped:

```c
#if GTK_CHECK_VERSION(4, 10, 0)
CAMLprim value ml_gtk_widget_get_opacity(value self_val) { ... }
#endif
```

**Member-level**: individual cases inside an enum converter:

```c
int gtk_enums_input_purpose_to_int(value v) {
    switch (Tag_val(v)) {
    case 0: return GTK_INPUT_PURPOSE_FREE_FORM;
    /* ... */
#if GTK_CHECK_VERSION(4, 14, 0)
    case 17: return GTK_INPUT_PURPOSE_TERMINAL;
#endif
    }
}
```

Version guards are applied via two sources:

1. **Override sexp** (`overrides/<ns>.sexp`): explicit
   `(version "X.Y")` directives added by contributors. This is the primary
   source of version information.
2. **GIR `version` attributes** on methods, properties, etc. (`version="X.Y"`),
   when present and valid in GIR.

---

## Properties

Properties are a GObject concept distinct from methods: they are named key-value
pairs registered on a class, accessible via `g_object_get` / `g_object_set` and
typed through `GValue`. The generator produces `get_<prop>` and `set_<prop>`
wrappers using `GValue` accessor macros (`c_stub_property.ml`).

Properties are skipped when:
- The property type is an array (`GValue` can expose boxed arrays, but the
  generator does not yet marshal arrays through `GValue`)
- The property has a corresponding getter/setter method (the method takes
  precedence to avoid duplication)
- The property type is not in `type_mappings`

---

## What Gets Skipped

The following patterns are suppressed by `filtering.ml` or by absent type mappings:

| Pattern | Handling |
|---------|---------|
| Unknown type | Method silently skipped — type not in `type_mappings` |
| `<varargs>` | Silently skipped — not parsed, treated as `void` |
| Callback parameters | Skipped — deferred (callbacks in methods, not signals) |
| `void*` / `gpointer` byte buffers | Skipped — `guint8` not in type_mappings intentionally |
| Array-typed properties | Skipped by `should_generate_property` |
| Interface parameters in L2 | Skipped — interface types don't have `as_<iface>` accessors yet |
| Static `<function>` elements | Not yet implemented (BUG-005) |
| Out-param arrays with no length | Skipped by `filtering.ml` |
| Double-pointer out-params not marked as arrays | Skipped by `filtering.ml` |
| GList with interface element type | Skipped — interface structs are opaque (BUG-009) |

When a method is skipped, it is absent from the generated output with no indication
at build time. At runtime the method simply does not exist in the OCaml API; callers
who need it must write a manual binding in `core/`.

Other patterns that are not yet handled include: callbacks as method parameters,
factory/constructor helpers, container-specific convenience methods, record field
accessors, callback-typed properties, `GHashTable`, union types, and async
`Gio` callback patterns.

For the full list of known limitations see
[ROADMAP.md](../ROADMAP.md).
