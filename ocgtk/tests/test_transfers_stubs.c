/* test_transfers_stubs.c: errors and bytes that count how many of them have not
 * been freed yet, and objects that OCaml has no function to create. */

#include <gtk/gtk.h>

#include <caml/mlvalues.h>
#include <caml/memory.h>

value Val_GError(const GError *error);
value Val_GBytes(GBytes *bytes);
value ml_gobject_val_of_ext(const void *gobject);

static int live_errors = 0;
static int live_bytes = 0;

static void error_init(GError *error) { (void)error; live_errors++; }
static void error_clear(GError *error) { (void)error; live_errors--; }
static void error_copy(const GError *from, GError *to)
{
    (void)from;
    (void)to;
}

static GError *counted_error(void)
{
    static GQuark domain = 0;
    if (domain == 0)
        domain = g_error_domain_register_static("ocgtk-test-error",
            sizeof(gpointer), error_init, error_copy, error_clear);
    return g_error_new_literal(domain, 7, "counted");
}

CAMLprim value ml_test_error(value unit)
{
    CAMLparam1(unit);
    CAMLlocal1(result);
    GError *error = counted_error();
    result = Val_GError(error);
    g_error_free(error);
    CAMLreturn(result);
}

CAMLprim value ml_test_live_errors(value unit)
{
    (void)unit;
    return Val_int(live_errors);
}

static void free_bytes(gpointer data)
{
    g_free(data);
    live_bytes--;
}

CAMLprim value ml_test_bytes(value string)
{
    CAMLparam1(string);
    gsize size = caml_string_length(string);
    char *data = g_malloc(size);
    memcpy(data, String_val(string), size);
    live_bytes++;
    CAMLreturn(Val_GBytes(g_bytes_new_with_free_func(data, size, free_bytes,
                                                     data)));
}

CAMLprim value ml_test_live_bytes(value unit)
{
    (void)unit;
    return Val_int(live_bytes);
}

CAMLprim value ml_test_task(value unit)
{
    CAMLparam1(unit);
    CAMLreturn(ml_gobject_val_of_ext(g_task_new(NULL, NULL, NULL, NULL)));
}

CAMLprim value ml_test_failed_task(value unit)
{
    CAMLparam1(unit);
    GTask *task = g_task_new(NULL, NULL, NULL, NULL);
    g_task_return_error(task, counted_error());
    CAMLreturn(ml_gobject_val_of_ext(task));
}

CAMLprim value ml_test_resolver(value unit)
{
    CAMLparam1(unit);
    CAMLreturn(ml_gobject_val_of_ext(g_simple_proxy_resolver_new(NULL, NULL)));
}

/* GTK has no public function that creates an event. This one has no device, and
 * so no axes. */
CAMLprim value ml_test_event_without_axes(value unit)
{
    CAMLparam1(unit);
    CAMLreturn(ml_gobject_val_of_ext(
        g_type_create_instance(gdk_delete_event_get_type())));
}

/* GTK has no function for the count, but it is the first field of the struct. */
CAMLprim value ml_test_formats_references(value target)
{
    CAMLparam1(target);
    GtkDropTargetAsync *object =
        *(GtkDropTargetAsync **)Data_custom_val(target);
    CAMLreturn(Val_int(*(guint *)gtk_drop_target_async_get_formats(object)));
}
