/* test_pointer_records_stubs.c: sends records that point to other memory
 * through their C converters and back. No bound function both takes and returns
 * one. */

#include <gtk/gtk.h>

#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/fail.h>

GtkRecentData *GtkRecentData_from_ml(value val, GtkRecentData *out);
value GtkRecentData_copy_to_ml(const GtkRecentData *ptr);
void GtkRecentData_clear(GtkRecentData *ptr);

PangoAnalysis *PangoAnalysis_from_ml(value val, PangoAnalysis *out);
value PangoAnalysis_copy_to_ml(const PangoAnalysis *ptr);
void PangoAnalysis_clear(PangoAnalysis *ptr);

value PangoAttribute_adopt_to_ml(const PangoAttribute *ptr);

CAMLprim value ml_test_recent_data_round_trip(value data)
{
    CAMLparam1(data);
    CAMLlocal1(result);
    GtkRecentData c_data;
    GtkRecentData_from_ml(data, &c_data);
    result = GtkRecentData_copy_to_ml(&c_data);
    GtkRecentData_clear(&c_data);
    CAMLreturn(result);
}

CAMLprim value ml_test_recent_data_all_null(value unit)
{
    CAMLparam1(unit);
    GtkRecentData c_data = {0};
    CAMLreturn(GtkRecentData_copy_to_ml(&c_data));
}

CAMLprim value ml_test_analysis_round_trip(value analysis)
{
    CAMLparam1(analysis);
    CAMLlocal1(result);
    PangoAnalysis c_analysis;
    PangoAnalysis_from_ml(analysis, &c_analysis);
    result = PangoAnalysis_copy_to_ml(&c_analysis);
    PangoAnalysis_clear(&c_analysis);
    CAMLreturn(result);
}

/* These make values that only a namespace-level function can. */

value PangoFontDescription_adopt_to_ml(const PangoFontDescription *ptr);
value PangoLanguage_copy_to_ml(const PangoLanguage *ptr);

CAMLprim value ml_test_font_description(value text)
{
    CAMLparam1(text);
    CAMLreturn(PangoFontDescription_adopt_to_ml(
        pango_font_description_from_string(String_val(text))));
}

CAMLprim value ml_test_language(value text)
{
    CAMLparam1(text);
    CAMLreturn(PangoLanguage_copy_to_ml(pango_language_from_string(String_val(text))));
}

CAMLprim value ml_test_pango_can_convert_attributes(value unit)
{
    CAMLparam1(unit);
    CAMLreturn(Val_bool(PANGO_VERSION_CHECK(1, 50, 0)));
}

/* The first attribute of a list written as text */
CAMLprim value ml_test_attribute(value text)
{
    CAMLparam1(text);
#if PANGO_VERSION_CHECK(1, 50, 0)
    PangoAttrList *list = pango_attr_list_from_string(String_val(text));
    if (list == NULL) caml_failwith("not an attribute list");
    GSList *attributes = pango_attr_list_get_attributes(list);
    PangoAttribute *first = pango_attribute_copy(attributes->data);
    g_slist_free_full(attributes, (GDestroyNotify)pango_attribute_destroy);
    pango_attr_list_unref(list);
    CAMLreturn(PangoAttribute_adopt_to_ml(first));
#else
    caml_failwith("needs Pango 1.50");
#endif
}

/* Pango can't parse a shape attribute from text. */
CAMLprim value ml_test_shape_attribute(value unit)
{
    CAMLparam1(unit);
    PangoRectangle ink = {1, 2, 3, 4};
    PangoRectangle logical = {5, 6, 7, 8};
    CAMLreturn(PangoAttribute_adopt_to_ml(pango_attr_shape_new(&ink, &logical)));
}
