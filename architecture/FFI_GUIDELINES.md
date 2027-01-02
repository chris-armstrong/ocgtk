# FFI Guidelines

## Canonical FFI Paths

Every OCaml-visible FFI value in ocgtk falls into one of seven Custom-block
kinds, each identified by a stable `struct custom_operations` pointer.  The
table below is the authoritative reference; use it when writing new bindings
or reading existing ones.

| Kind | ops struct (extern) | identifier | Allocator | Reader |
|------|---------------------|------------|-----------|--------|
| GObject | `ocgtk_gobject_ops` | `"ocgtk.gobject"` | `ml_gobject_val_of_ext` | `ml_gobject_ext_of_val` (or per-class `<X>_val` macros from generated `<ns>_decls.h`) |
| GIR record (opaque or boxed, but not a [value record](#record-ownership)) | `ocgtk_gir_record_ops` | `"ocgtk.gir_record"` | `ml_gir_record_val_ptr` / `ml_gir_record_val_ptr_with_type` / `ml_gir_record_val_static`, normally through a per-record converter (see [Record ownership](#record-ownership)) | `ml_gir_record_ptr_val(v, "<TypeName>")` (or per-record `<X>_val` macros) |
| GVariant | `ocgtk_gvariant_ops` | `"ocgtk.gvariant"` | `Val_GVariant` | `GVariant_val` |
| GVariantType | `ocgtk_gvariant_type_ops` | `"ocgtk.gvariant_type"` | `Val_GVariantType` | `GVariantType_val` |
| GBytes | `ocgtk_gbytes_ops` | `"ocgtk.gbytes"` | `Val_GBytes` | `GBytes_val` |
| GValue | `ocgtk_gvalue_ops` | `"ocgtk.gvalue"` | (internal — `GObject.Value` module) | `GValue_val` |
| GClosure | `ocgtk_gclosure_ops` | `"ocgtk.gclosure"` | (internal — signal infrastructure) | `GClosure_val` |

All seven `extern struct custom_operations ocgtk_<kind>_ops` declarations are
in `ocglib/value_kinds.h`.  Include that header to access them.

## Record ownership

A record's custom block frees its C memory when it is finalised, so a stub must
say who owns the pointer it is wrapping. Each generated `<ns>_decls.h` declares
a converter for each answer:

| Converter | Use it for | What it does |
|-----------|------------|--------------|
| `<X>_adopt_to_ml(ptr)` | memory the caller must free (`transfer-ownership="full"`, constructors) | wraps the pointer; the finaliser frees it |
| `<X>_copy_to_ml(ptr)` | memory that belongs to C: `transfer-ownership="none"`, a struct on the stub's stack, a struct embedded in an array | copies, then wraps the copy |
| `<X>_static_to_ml(ptr)` | records C allocates once and never frees, such as `GIOExtension` | wraps the pointer; the finaliser does nothing |
| `<X>_val(v)` | an argument C only reads during the call | the pointer inside the block, which stays the block's |
| `<X>_copy_from_ml(v)` | an argument or instance C takes over (`transfer-ownership="full"`) | a copy for C to free |

Not every record has every converter. `gir_gen/lib/record_ownership.ml` sorts
records into six kinds, and generates only the converters that are safe for
each kind:

- **Value records** hold only plain data (see below) and have no private field,
  such as `GdkRGBA`. They are OCaml records, not custom blocks.
  - Converters: `<X>_copy_to_ml`, `<X>_adopt_to_ml`, `<X>_from_ml`,
    `<X>_copy_from_ml` and `<X>_val`.
  - `<X>_copy_to_ml` builds the OCaml record, and `<X>_adopt_to_ml` also frees
    the struct. `<X>_from_ml(v, out)` fills in the struct `out`. It raises
    `Invalid_argument` for a number that doesn't fit its field.
  - `<X>_val(v)` points to a struct in the block of C code that calls it. The
    pointer is invalid after that block, so never store it. To keep the struct
    from inside a loop, copy it (`array[i] = *<X>_val(v)`).
  - An OCaml record with only `float` fields is a block of unboxed doubles, so
    its converters use `Double_flat_field`. The same goes for a `float array`,
    with `Double_array_field`.
- **Value records with pointers** have no GType, and have public fields that
  point to strings, arrays of strings, GObjects or boxed records, such as
  `GtkRecentData`. They are OCaml records too.
  - Converters: `<X>_copy_to_ml`, `<X>_from_ml` and `<X>_clear`.
  - `<X>_from_ml(v, out)` copies the strings, and lends the GObjects and boxed
    records. After the C call, `<X>_clear(out)` frees the copies. It does not
    free the struct itself.
  - There is no `<X>_val`, because its caller could not clear the struct. There
    is no `<X>_adopt_to_ml` or `<X>_copy_from_ml` either, because nothing says
    how C would allocate or free what the struct points to. A stub that needs
    one of the three does not compile.
- **Boxed records** are other records with a GType, such as `GtkTreePath`.
  - Converters: `<X>_adopt_to_ml`, `<X>_copy_to_ml`, `<X>_copy_from_ml` and
    `<X>_val`.
  - Copies are made with `g_boxed_copy`, and the finaliser calls
    `g_boxed_free`. For most reference-counted records, such as `PangoLayoutLine`,
    the copy is a new reference to the same record.
- **Plain data records** have no GType, and their fields are only numbers,
  enums, and fixed-size arrays or structs of these. They have a private field,
  or they would be value records.
  - Converters: `<X>_adopt_to_ml`, `<X>_copy_to_ml`, `<X>_copy_from_ml` and
    `<X>_val`.
  - Copies duplicate the bytes of the struct, and the finaliser calls `g_free`.
- **Plain records with pointers** have no GType, and have fields that point to
  other memory that can't be converted, such as a `gpointer` or a callback, or
  that the GIR does not describe. `GInputVector` and `GActionEntry` are examples.
  - Converters: `<X>_adopt_to_ml` and `<X>_val`.
  - The finaliser calls `g_free`. There are no copy converters, because a copy
    of the bytes would share the memory the fields point to. Functions that
    return a borrowed record of this kind are not generated.
- **Records owned by C** have no GType and no public fields, such as
  `GIOExtension`.
  - Converters: `<X>_static_to_ml`, `<X>_adopt_to_ml` and `<X>_val`.
  - A borrowed record uses `<X>_static_to_ml`. Its finaliser does nothing,
    because C keeps the record for the life of the program. A
    function that hands one over would use `<X>_adopt_to_ml`, whose finaliser
    calls `g_free`; no bound function does at present.

### Records that are only valid during a callback

C sometimes passes a callback a pointer to a struct that it frees soon after the
callback returns. The `GtkTextIter` that a signal handler gets is an example: it
is usually on the C stack.

1. Wrap the pointer with `ml_gir_record_val_borrowed(type, ptr)`. The OCaml value
   points to C's struct and doesn't own it, so its finaliser frees nothing.
2. Call `ml_gir_record_expire(v)` as soon as the callback has returned or raised.
   This clears the pointer in the OCaml value. Any later use raises `Failure`
   instead of reading freed memory.

### Records that point into another value

Some records are only valid while the value they came from is, such as a
`PangoAttrIterator` and its `PangoAttrList`. Owning the record is not enough,
because the collector can free the other value first. Such a stub also needs an
owner, from `ocglib/wrappers.h`:

```c
ocgtk_owner *owner = ml_owner_of_copy(self);
PangoAttrIterator *result = pango_attr_list_get_iterator(ml_owner_ptr(owner));
CAMLreturn(ml_hold_owner(PangoAttrIterator_adopt_to_ml(result), owner));
```

- `ml_owner_of_value(v)` keeps the GObject or the boxed record in `v`.
- `ml_owner_of_copy(v)` keeps a private copy of a boxed record or a string, for a
  value that must not change or move.
- `ml_hold_owner(result, owner)` attaches the owner to the records in `result`.
  The owner is freed with the last of them.

Create the owner right before the C call, because nothing frees it if a
conversion raises. Generated stubs do this for the
[`(borrows_from ...)` override](./gir_gen/overrides.md).

## The Registry and `ocgtk_classify`

`ocglib/value_kinds.h` exposes the seven extern `custom_operations`
structs described above, along with the `ocgtk_kind` enum and the
`ocgtk_classify(value v) -> ocgtk_kind` function (implemented in
`ocglib/wrappers.c`).  `ocgtk_classify` is the canonical way to ask
"what kind of FFI value am I holding?" at dynamic-dispatch sites — for example
signal marshallers and `GValue`↔OCaml decoders.

**Pointer comparison is preferred** over identifier-string comparison:

```c
/* Preferred — single pointer load, no strcmp */
if (Custom_ops_val(v) == &ocgtk_gobject_ops) { ... }

/* Also available — but slower and unnecessary in this codebase */
if (strcmp(Custom_ops_val(v)->identifier, "ocgtk.gobject") == 0) { ... }
```

Pointer comparison is faster, it is stronger (it proves the value came through
the same translation-unit chain as the ops struct definition), and ocgtk has no
dynamic loading where string comparison would be safer.

The `OCGTK_ASSERT_OPS(v, ops_ptr)` macro (defined in `value_kinds.h`) is
provided for asserting accessors.  In `NDEBUG` builds it compiles away; the
load is a single pointer comparison.

## FFI History — Retired Abstractions

The following helpers have been deleted from the codebase.  Do not reintroduce
them.

**`val_of_ext` / `ext_of_val`** (1-field Abstract block, payload at
`Data_abstract_val`) — retired in **Phase 6** of the value-kinds-registry plan.
Their two remaining callers were inlined into their respective translation units:

- `Val_lookup_info` / `Lookup_info_val` replaced by `static inline
  val_lookup_info` / `lookup_info_val` in `wrappers.c` (TU-internal, used by
  `ml_lookup_from_c` and `ml_lookup_to_c`).
- `Val_GMainLoop` / `GMainLoop_val` in `ml_glib.c` migrated to direct
  `caml_alloc(1, Abstract_tag)` + `Data_abstract_val` reads, with writer and
  reader now consistent (the old reader incorrectly used `Field(val, 0)`).

**`Val_pointer` / `Pointer_val`** (2-field Abstract block, payload at field 1)
— a separate, incompatible Abstract-block layout — **was deleted in Phase 0a**
of the value-kinds-registry plan.  The two Abstract-block layouts (1-field and
2-field) are NOT interchangeable, and neither is compatible with Custom blocks.
Do not reintroduce `Val_pointer` / `Pointer_val`.

## Adding a New Kind (Recipe)

Follow these steps when adding a new custom-block kind to the registry.

1. **Define the ops struct** in the appropriate `.c` file with
   `"ocgtk.<kind>"` as the identifier and the correct finalizer:
   ```c
   struct custom_operations ocgtk_<kind>_ops = {
       "ocgtk.<kind>",
       finalize_<kind>,
       custom_compare_default,
       custom_hash_default,
       custom_serialize_default,
       custom_deserialize_default,
       custom_compare_ext_default
   };
   ```

2. **Promote to `extern`** and add the declaration to `value_kinds.h`:
   ```c
   extern struct custom_operations ocgtk_<kind>_ops;  /* "ocgtk.<kind>" */
   ```

3. **Add an enum value** `OCGTK_KIND_<KIND>` to the `ocgtk_kind` enum in
   `value_kinds.h`, before `OCGTK_KIND_OPAQUE_BLOCK`.

4. **Extend the switch** in `ocgtk_classify` (in `wrappers.c`) to return the
   new kind for the new ops pointer:
   ```c
   if (ops == &ocgtk_<kind>_ops) return OCGTK_KIND_<KIND>;
   ```

5. **Write an asserting accessor** — typical form is a pointer cast through
   `Data_custom_val`, guarded by `OCGTK_ASSERT_OPS`:
   ```c
   static inline <C type>* <kind>_val(value v) {
       OCGTK_ASSERT_OPS(v, ocgtk_<kind>_ops);
       return (<C type>*)Data_custom_val(v);
   }
   ```

6. **Add a test case** to `ocgtk/tests/test_value_kinds.ml` covering the
   classification round-trip for the new kind.

## OCaml/C FFI Critical Lessons

### 1. GValue Memory Management

**Critical**: GValues cannot be shallow-copied with memcpy. Use g_value_copy:

```c
/* WRONG - shallow copy, dangling pointers */
memcpy(dest_gvalue, src_gvalue, sizeof(GValue));

/* RIGHT - deep copy */
g_value_init(dest_gvalue, G_VALUE_TYPE(src_gvalue));
g_value_copy(src_gvalue, dest_gvalue);
```

**ml_gvalue wrapper pattern**:
```c
typedef struct {
    GValue gvalue;
    int initialized;  // Track initialization for safe finalization
} ml_gvalue;
```

### 2. GClosure Pattern (from lablgtk3)

Store OCaml closure **directly** in `closure->data`:
```c
GClosure *closure = g_closure_new_simple(sizeof(GClosure), (gpointer)callback);
caml_register_global_root((value*)&closure->data);  // Prevent GC
g_closure_set_marshal(closure, ml_closure_marshal);
g_closure_add_invalidate_notifier(closure, NULL, ml_closure_invalidate);
g_closure_ref(closure);
g_closure_sink(closure);
```

In marshaller:
```c
value callback = (value)closure->data;  // Direct access
caml_callback_exn(callback, argv_val);
```

In invalidate notifier:
```c
caml_remove_global_root((value*)&closure->data);  // Cleanup
```

### 3. Debugging FFI Issues

**File-based debugging** when stderr doesn't work:
```c
FILE *f = fopen("/tmp/debug.txt", "a");
if (f) {
    fprintf(f, "Debug: value = %p\n", (void*)val);
    fclose(f);
}
```

**Check pointer values** to catch corruption early:
```c
fprintf(f, "Created: %p, Received: %p\n", original_ptr, received_ptr);
// If different, wrapping/unwrapping is broken!
```

### 4. GC Safety: Always Use CAMLlocal for Local `value` Variables

**Rule**: Every local C variable of type `value` MUST be declared with `CAMLlocal1` (or `CAMLlocal2`, etc.), not as a plain C stack variable.

**Why**: The OCaml GC can only run during OCaml allocations, but this is a fragile invariant. A bare `value result = Val_*(...)` on the C stack is not a GC root. If any allocation is ever inserted between the `Val_*` call and `CAMLreturn`, the GC may move or collect the object that `result` points to, causing a silent use-after-free.

**Wrong** (currently safe but violates FFI contract):
```c
CAMLprim value ml_g_variant_get_variant(value v) {
    CAMLparam1(v);
    GVariant *child = g_variant_get_variant(GVariant_val(v));
    value result = Val_GVariant(child);   /* NOT a GC root! */
    g_variant_unref(child);
    CAMLreturn(result);
}
```

**Right**:
```c
CAMLprim value ml_g_variant_get_variant(value v) {
    CAMLparam1(v);
    CAMLlocal1(result);                   /* registered GC root */
    GVariant *child = g_variant_get_variant(GVariant_val(v));
    result = Val_GVariant(child);
    g_variant_unref(child);
    CAMLreturn(result);
}
```

**Also applies to `CAMLreturn(Val_*(...))`**: Calling `Val_*` directly inside `CAMLreturn` is fine — the macro captures the result into a compiler-managed variable before popping the GC frame. But if you need to use the value before returning, always use `CAMLlocal`.

**Note on C pointers (`GVariant*`, `GObject*`, etc.)**: These are GLib-managed heap pointers, not OCaml values. The OCaml GC does not move or collect them. Only OCaml `value` variables need GC root registration.

**Never store a raw C pointer in a scanned OCaml block** (`Store_field` into a
tag < `No_scan_tag` block, `caml_alloc` field of a record/tuple/array): the GC
treats every field of such a block as a well-formed OCaml value and will
follow the pointer during any collection triggered afterwards — reading
arbitrary memory at the pointer as a block header and chasing it into the C
stack. This crashed the closure marshaller: `Store_field(argv, 2,
(value)param_values)` segfaulted whenever a major GC ran inside a signal
callback. If a C pointer must cross into OCaml, either copy what it points to
into OCaml-owned storage (deep copy), or wrap it in a custom block / a block
with a non-scanned tag.

### 5. Common Pitfalls

| Pitfall | Symptom | Solution |
|---------|---------|----------|
| memcpy GValues | Segfault on access/finalization | Use g_value_init + g_value_copy |
| Raw C pointer stored via Store_field | GC crash/corruption on the next collection | Deep copy into OCaml-owned values, or custom/non-scanned block |
| Forgetting ml_gvalue.initialized flag | Segfault in finalizer | Always set after initialization |
| `value result = Val_*(...)` without CAMLlocal | Silent GC corruption if allocation added later | Always use `CAMLlocal1(result)` |
| Not checking lablgtk3 | Hours of debugging | **ALWAYS check lablgtk3 first!** |

**Note**: All GObject/record/variant values use Custom blocks — use the
allocator and reader listed in the **Canonical FFI Paths** table at the top of
this document.  `Val_pointer`/`Pointer_val` (deleted in phase-0a) and
`val_of_ext`/`ext_of_val` (legacy, phase-6 retirement) are covered in the
**Legacy Paths** section above.

## Security

### Allocation Safety

- **Check all allocation results**: `malloc`, `g_new`, `g_malloc` can return NULL.
  Raise `caml_raise_out_of_memory()` on failure.
- **Check integer overflow before allocation**: before `count * item_size`,
  verify `count <= SIZE_MAX / item_size`.
- **Free resources on all error paths**: before calling `caml_failwith` or
  `caml_raise_*`, free all locally allocated resources (or document intentional
  leaks for small, rare allocations).

### Pointer and Buffer Safety

- **Validate pointer arguments before dereference**: check for NULL after
  unwrapping, raise `caml_invalid_argument` with a descriptive message.
- **Validate buffer bounds for memcpy/strcpy**: ensure `src_len <= dest_size`,
  check `src != NULL` and `dest != NULL` when `len > 0`.
- **NULL-terminate after strncpy**: always `buffer[size-1] = '\0'`.
- **Never use unbounded strlen on external pointers**: use `strnlen` with a
  reasonable maximum.

### GLib/GTK Patterns

- **Check g_object_new result**: can return NULL; raise on failure.
- **Handle GError properly**: `caml_failwith` never returns. Either document
  intentional leaks, use stack buffers, or use static strings.
- **Validate GList/GSList structure during conversion**: check `Is_block` and
  `Wosize_val >= 2` for each cell; free allocated GList on error before raising.
- **Reference counting**: every OCaml value that wraps an object owns one
  reference to it, and the value's finalizer releases that reference. Whether a
  stub has to add a reference depends on `transfer-ownership` in the GIR:

  | Object | `none` or `floating` | `full` |
  | --- | --- | --- |
  | Returned by C, including from a constructor | C doesn't give the caller a reference, so call `ml_object_ref_sink(obj)` before wrapping it | C gives the caller a reference, so wrap `obj` directly. Adding another reference leaks the object |
  | Passed to C, as an argument or as the instance | C only uses the object during the call or adds its own reference, so pass `X_val(v)` | C takes ownership of a reference, so pass `ml_object_ref_of_val(v)`, which adds one for C. Without it, C would release the reference that the OCaml value owns |

  Use the `ml_object_*` functions instead of `g_object_ref` and
  `g_object_ref_sink`. They also work for `GtkExpression`, `GskRenderNode` and
  `GdkEvent`, which are reference counted but aren't GObjects.

### Finalizers

- **A finalizer must not call `g_object_unref` or `g_boxed_free`.** If that
  releases the last reference to an object, GTK runs the object's signal
  handlers, which can be OCaml code. This isn't safe in a finalizer, for two
  reasons:
  - Finalizers run during garbage collection, and running OCaml code then crashes
    the program.
  - Finalizers can run on any domain, but GTK only works on one thread.
- **Pass the value to `ml_release_later` instead**, wrapped in a `GValue`, as the
  finalizers in `wrappers.c` do. This applies to boxed records too, because a
  record can contain references to objects.
- `ml_release_later` adds the value to a queue. The values in the queue are
  released on the main loop's thread, the next time the loop runs, and never in
  the middle of another callback. In a program without a main loop, they are
  released at the end of a later major collection, on the thread that called
  `Main.init`. This works with any number of domains. GTK can run on any one of
  them, except on macOS, where it has to run on the thread that the program
  started on.
- A test that checks whether an object was freed has to call
  `Gobject.release_collected ()` after `Gc.full_major ()`. This empties the queue
  immediately.

### Callback Safety

- **Use caml_callback_exn and check Is_exception_result**: log or handle
  exceptions; never silently swallow them.
- **Don't store pointers to temporary data in OCaml values**: if the C pointer
  lifetime is shorter than the OCaml value lifetime, document the constraint
  or copy the data.
- **Protect closures with global roots**: `caml_register_global_root` when
  storing OCaml values in C structures; `caml_remove_global_root` on destroy.

- **Enter and leave every callback**: GLib can call back while the main loop waits
  without the OCaml runtime lock (GDK on macOS does). Put
  `ml_enter_callback` and `ml_leave_callback` (`wrappers.h`) around anything that
  uses the runtime, including `caml_remove_global_root` in a destroy function.
- **Don't let an exception leave a callback**: it would jump over GLib's C code.
  Log it with `ml_log_exception`.

### Integer Safety

- **Validate integer ranges**: check for negative where invalid, maximum values,
  and overflow in calculations.
- **OCaml int range**: on 64-bit, OCaml ints are 63-bit (tagged). Use
  `caml_copy_int32`/`int64`/`nativeint` for full-range integers.

### Use-After-Free Prevention

- Use custom blocks with finalizers that NULL the pointer after cleanup.
- Connect to GTK "destroy" signals to NULL stored widget pointers.
- Never access a GObject after `g_object_unref`.

### Code Review Checklist

- [ ] All malloc/g_new results checked for NULL
- [ ] Integer overflow checked before allocation calculations
- [ ] Resources freed on all error paths (or documented intentional leak)
- [ ] CAMLparam/CAMLlocal/CAMLreturn used correctly
- [ ] Global roots registered/removed for OCaml values in C structures
- [ ] No shallow copies of GValue or complex structures
- [ ] NULL pointer checks before dereferencing
- [ ] Integer ranges validated
- [ ] caml_callback_exn used and results checked
- [ ] Temporary C pointers not stored in OCaml values
- [ ] Reference counting follows `transfer-ownership`, for results and for arguments
