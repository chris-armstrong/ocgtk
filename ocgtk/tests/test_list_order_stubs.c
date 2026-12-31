/* test_list_order_stubs.c: the C side of the list order tests.
 *
 * Nothing here uses the converters to work out what the order should be. A
 * list is built by appending, and read by following ->next from its head. */

#include <gtk/gtk.h>

#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>
#include <caml/fail.h>

#include "wrappers.h"

value PangoGlyphItem_copy_to_ml(const PangoGlyphItem *ptr);

/* ========== The converters of ocglib, on lists of strings ========== */

/* "abc" -> "a", "b", "c", first letter at the head */
static GList *glist_of_letters(value letters)
{
    GList *list = NULL;
    for (mlsize_t i = 0; i < caml_string_length(letters); i++)
        list = g_list_append(list, g_strndup(String_val(letters) + i, 1));
    return list;
}

static GSList *gslist_of_letters(value letters)
{
    GSList *list = NULL;
    for (mlsize_t i = 0; i < caml_string_length(letters); i++)
        list = g_slist_append(list, g_strndup(String_val(letters) + i, 1));
    return list;
}

static value letter_to_ml(gpointer letter) { return caml_copy_string(letter); }
static gpointer letter_of_ml(value letter) { return g_strdup(String_val(letter)); }

CAMLprim value ml_test_glist_macro_to_ml(value letters)
{
    CAMLparam1(letters);
    CAMLlocal3(result, item, cell);
    GList *list = glist_of_letters(letters);
    Val_GList_with(list, result, item, cell, caml_copy_string(_tmp->data));
    g_list_free_full(list, g_free);
    CAMLreturn(result);
}

CAMLprim value ml_test_gslist_macro_to_ml(value letters)
{
    CAMLparam1(letters);
    CAMLlocal3(result, item, cell);
    GSList *list = gslist_of_letters(letters);
    Val_GSList_with(list, result, item, cell, caml_copy_string(_tmp->data));
    g_slist_free_full(list, g_free);
    CAMLreturn(result);
}

CAMLprim value ml_test_glist_function_to_ml(value letters)
{
    CAMLparam1(letters);
    CAMLlocal1(result);
    GList *list = glist_of_letters(letters);
    result = Val_GList(list, letter_to_ml);
    g_list_free_full(list, g_free);
    CAMLreturn(result);
}

CAMLprim value ml_test_gslist_function_to_ml(value letters)
{
    CAMLparam1(letters);
    CAMLlocal1(result);
    GSList *list = gslist_of_letters(letters);
    result = Val_GSList(list, letter_to_ml);
    g_slist_free_full(list, g_free);
    CAMLreturn(result);
}

/* Reads the list from its head, then frees it. */
static value read_glist(GList *list)
{
    GString *letters = g_string_new(NULL);
    for (GList *l = list; l != NULL; l = l->next) {
        g_assert(l->next == NULL || l->next->prev == l);
        g_string_append(letters, l->data);
    }
    value result = caml_copy_string(letters->str);
    g_string_free(letters, TRUE);
    g_list_free_full(list, g_free);
    return result;
}

static value read_gslist(GSList *list)
{
    GString *letters = g_string_new(NULL);
    for (GSList *l = list; l != NULL; l = l->next)
        g_string_append(letters, l->data);
    value result = caml_copy_string(letters->str);
    g_string_free(letters, TRUE);
    g_slist_free_full(list, g_free);
    return result;
}

CAMLprim value ml_test_glist_macro_of_ml(value letters)
{
    CAMLparam1(letters);
    GList *list = NULL;
    GList_val_with(letters, list, g_strdup(String_val(Field(_iter, 0))));
    CAMLreturn(read_glist(list));
}

CAMLprim value ml_test_gslist_macro_of_ml(value letters)
{
    CAMLparam1(letters);
    GSList *list = NULL;
    GSList_val_with(letters, list, g_strdup(String_val(Field(_iter, 0))));
    CAMLreturn(read_gslist(list));
}

CAMLprim value ml_test_glist_function_of_ml(value letters)
{
    CAMLparam1(letters);
    CAMLreturn(read_glist(GList_val(letters, letter_of_ml)));
}

CAMLprim value ml_test_gslist_function_of_ml(value letters)
{
    CAMLparam1(letters);
    CAMLreturn(read_gslist(GSList_val(letters, letter_of_ml)));
}

/* ========== What C returns, read without the converters ========== */

/* An OCaml array of the elements' addresses, from the head */
static value addresses(const GSList *list)
{
    CAMLparam0();
    CAMLlocal2(result, address);
    guint n = g_slist_length((GSList *)list);
    result = caml_alloc(n, 0);
    for (guint i = 0; i < n; i++, list = list->next) {
        address = caml_copy_nativeint((intnat)list->data);
        Store_field(result, i, address);
    }
    CAMLreturn(result);
}

CAMLprim value ml_test_address(value object)
{
    return caml_copy_nativeint((intnat)ml_gobject_ext_of_val(object));
}

/* The caller doesn't own this list. */
CAMLprim value ml_test_size_group_widgets(value group)
{
    CAMLparam1(group);
    CAMLreturn(addresses(
        gtk_size_group_get_widgets(GTK_SIZE_GROUP(ml_gobject_ext_of_val(group)))));
}

#define TEXT_ITER(val) ((GtkTextIter *)ml_gir_record_ptr_val((val), "GtkTextIter"))

static value addresses_free(GSList *list)
{
    value result = addresses(list);
    g_slist_free(list);
    return result;
}

CAMLprim value ml_test_text_iter_tags(value iter)
{
    CAMLparam1(iter);
    CAMLreturn(addresses_free(gtk_text_iter_get_tags(TEXT_ITER(iter))));
}

CAMLprim value ml_test_text_iter_toggled_tags(value iter)
{
    CAMLparam1(iter);
    CAMLreturn(addresses_free(gtk_text_iter_get_toggled_tags(TEXT_ITER(iter), TRUE)));
}

CAMLprim value ml_test_text_iter_marks(value iter)
{
    CAMLparam1(iter);
    CAMLreturn(addresses_free(gtk_text_iter_get_marks(TEXT_ITER(iter))));
}

CAMLprim value ml_test_builder_objects(value builder)
{
    CAMLparam1(builder);
    CAMLreturn(addresses_free(
        gtk_builder_get_objects(GTK_BUILDER(ml_gobject_ext_of_val(builder)))));
}

CAMLprim value ml_test_accessible_list_objects(value list)
{
    CAMLparam1(list);
    CAMLlocal1(result);
#if GTK_CHECK_VERSION(4, 14, 0)
    GList *objects = gtk_accessible_list_get_objects(
        (GtkAccessibleList *)ml_gir_record_ptr_val(list, "GtkAccessibleList"));
    /* A GList node starts with the two fields of a GSList node. */
    result = addresses((GSList *)objects);
    g_list_free(objects);
#else
    caml_failwith("needs GTK 4.14");
#endif
    CAMLreturn(result);
}

/* The row of each selected item, from the head */
CAMLprim value ml_test_icon_view_selected_items(value view)
{
    CAMLparam1(view);
    CAMLlocal1(result);
    GList *list = gtk_icon_view_get_selected_items(
        GTK_ICON_VIEW(ml_gobject_ext_of_val(view)));
    result = caml_alloc(g_list_length(list), 0);
    int i = 0;
    for (GList *l = list; l != NULL; l = l->next)
        Store_field(result, i++, Val_int(gtk_tree_path_get_indices(l->data)[0]));
    g_list_free_full(list, (GDestroyNotify)gtk_tree_path_free);
    CAMLreturn(result);
}

CAMLprim value ml_test_file_for_path(value path)
{
    CAMLparam1(path);
    CAMLreturn(ml_gobject_val_of_ext(g_file_new_for_path(String_val(path))));
}

/* ========== Pango records that OCaml can't look into ========== */

CAMLprim value ml_test_attribute_start(value attribute)
{
    const PangoAttribute *attr = ml_gir_record_ptr_val(attribute, "PangoAttribute");
    return Val_int(attr->start_index);
}

CAMLprim value ml_test_attribute_type(value attribute)
{
    const PangoAttribute *attr = ml_gir_record_ptr_val(attribute, "PangoAttribute");
    return Val_int(attr->klass->type);
}

/* The types of the attributes at the start of the text, from the head */
CAMLprim value ml_test_first_attribute_types(value attributes)
{
    CAMLparam1(attributes);
    CAMLlocal1(result);
    PangoAttrIterator *iter = pango_attr_list_get_iterator(
        (PangoAttrList *)ml_gir_record_ptr_val(attributes, "PangoAttrList"));
    GSList *list = pango_attr_iterator_get_attrs(iter);
    result = caml_alloc(g_slist_length(list), 0);
    int i = 0;
    for (GSList *l = list; l != NULL; l = l->next)
        Store_field(result, i++, Val_int(((PangoAttribute *)l->data)->klass->type));
    g_slist_free_full(list, (GDestroyNotify)pango_attribute_destroy);
    pango_attr_iterator_destroy(iter);
    CAMLreturn(result);
}

CAMLprim value ml_test_first_glyph_item(value layout)
{
    CAMLparam1(layout);
    PangoLayoutLine *line = pango_layout_get_line_readonly(
        PANGO_LAYOUT(ml_gobject_ext_of_val(layout)), 0);
    CAMLreturn(PangoGlyphItem_copy_to_ml(line->runs->data));
}

CAMLprim value ml_test_glyph_item_offset(value item)
{
    const PangoGlyphItem *glyph_item = ml_gir_record_ptr_val(item, "PangoGlyphItem");
    return Val_int(glyph_item->item->offset);
}
