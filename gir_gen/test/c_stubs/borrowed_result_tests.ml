(* Results that point into the value they came from: what a stub passes to C,
   what it attaches to the result, and which overrides are refused. *)

open Gir_gen_lib.Types
module Loader = Gir_gen_lib.Namespace_loader
module C_stub_method = Gir_gen_lib.Generate.C_stub_method
module C_stub_constructor = Gir_gen_lib.Generate.C_stub_constructor

let check = Alcotest.check

let method_ ?(parameters = "") ?(attributes = "") name result =
  Fmt.str
    {|<method name="%s" c:identifier="gtk_%s" %s>
        <return-value transfer-ownership="none">%s</return-value>
        <parameters>%s</parameters>
      </method>|}
    name name attributes result parameters

let parameter ?(attributes = "") name content =
  Fmt.str {|<parameter name="%s" transfer-ownership="none" %s>%s</parameter>|}
    name attributes content

let cursor = {|<type name="Cursor" c:type="GtkCursor*"/>|}
let number = {|<type name="gint" c:type="int"/>|}
let text = {|<type name="utf8" c:type="const char*"/>|}

let cursors =
  Fmt.str {|<type name="GLib.SList" c:type="GSList*">%s</type>|} cursor

let boxed name body =
  Fmt.str
    {|<record name="%s" c:type="Gtk%s" glib:type-name="Gtk%s"
         glib:get-type="gtk_%s_get_type">%s</record>|}
    name name name
    (String.lowercase_ascii name)
    body

let gir =
  Helpers.wrap_namespace
    (String.concat "\n"
       [
         boxed "Cursor"
           (Fmt.str
              {|<field name="page"><type name="Page" c:type="GtkPage*"/></field>
                <field name="index">%s</field>
                <constructor name="new" c:identifier="gtk_cursor_new">
                  <return-value transfer-ownership="full">%s</return-value>
                  <parameters>%s%s</parameters>
                </constructor>
                <method name="get_page" c:identifier="gtk_cursor_get_page">
                  <return-value transfer-ownership="none">
                    <type name="Page" c:type="GtkPage*"/>
                  </return-value>
                </method>
                <method name="assign" c:identifier="gtk_cursor_assign">
                  <return-value transfer-ownership="none">
                    <type name="none" c:type="void"/>
                  </return-value>
                  <parameters>
                    <instance-parameter name="cursor" transfer-ownership="none">
                      <type name="Cursor" c:type="GtkCursor*"/>
                    </instance-parameter>
                    <parameter name="other" transfer-ownership="none">
                      <type name="Cursor" c:type="const GtkCursor*"/>
                    </parameter>
                  </parameters>
                </method>|}
              number cursor (parameter "start" number) (parameter "text" text)
           ^ method_ "advance" number);
         boxed "Book"
           (method_ "book_cursor" cursor
           ^ method_ "try_cursor" cursor ~attributes:{|throws="1"|}
           ^ method_ "size" number);
         {|<class name="Page" c:type="GtkPage" parent="GObject.Object"
             glib:type-name="GtkPage" glib:get-type="gtk_page_get_type">|};
         method_ "cursor" cursor;
         method_ "cursors" cursors;
         method_ "find" cursor
           ~parameters:
             (parameter "text" text
             ^ parameter "hint" text ~attributes:{|nullable="1"|});
         "</class>";
       ])

let load overrides =
  Helpers.load_namespace gir
    ~overrides:(Fmt.str "(overrides (library \"Gtk\") %s)" overrides)

let load_ok overrides =
  match load overrides with
  | Ok loaded -> loaded.ctx
  | Error error -> Alcotest.fail (Loader.format_error error)

let find name name_of members =
  List.find_opt (fun member -> String.equal (name_of member) name) members
  |> Helpers.assert_some_value name

let record ctx name =
  find name (fun (r : gir_record) -> r.record_name) ctx.records

let stub_of_method ctx ~c_type ~class_name methods name =
  let meth = find name (fun (m : gir_method) -> m.method_name) methods in
  C_stub_method.generate_c_method ~ctx ~c_type meth class_name

let page_stub overrides name =
  let ctx = load_ok (Fmt.str "(class Page %s)" overrides) in
  let page = find "Page" (fun (c : gir_class) -> c.class_name) ctx.classes in
  stub_of_method ctx ~c_type:"GtkPage" ~class_name:"Page" page.methods name

let record_stub overrides record_name name =
  let ctx = load_ok (Fmt.str "(record %s %s)" record_name overrides) in
  stub_of_method ctx ~c_type:("Gtk" ^ record_name) ~class_name:record_name
    (record ctx record_name).methods name

let test_object () =
  Helpers.check_contains
    (page_stub "(method cursor (borrows_from self))" "cursor")
    [
      "ocgtk_owner *owner = ml_owner_of_value(self);";
      "gtk_cursor(ml_owner_ptr(owner))";
      "CAMLreturn(ml_hold_owner(GtkCursor_copy_to_ml(result), owner));";
    ]

let test_list () =
  Helpers.check_contains
    (page_stub "(method cursors (borrows_from self))" "cursors")
    [
      "gtk_cursors(ml_owner_ptr(owner))";
      "CAMLreturn(ml_hold_owner(result, owner));";
    ]

let test_copied_record () =
  Helpers.check_contains
    (record_stub "(method book_cursor (borrows_from self copy))" "Book"
       "book_cursor")
    [
      "ocgtk_owner *owner = ml_owner_of_copy(self);";
      "gtk_book_cursor(ml_owner_ptr(owner))";
    ]

let test_copied_string () =
  Helpers.check_contains
    (page_stub "(method find (borrows_from text copy))" "find")
    [
      "ocgtk_owner *owner = ml_owner_of_copy(arg1);";
      "gtk_find(GtkPage_val(self), ml_owner_ptr(owner), \
       String_option_val(arg2))";
    ]

let test_constructor () =
  let ctx =
    load_ok "(record Cursor (constructor new (borrows_from text copy)))"
  in
  let ctor =
    find "new"
      (fun (c : gir_constructor) -> c.ctor_name)
      (record ctx "Cursor").constructors
  in
  Helpers.check_contains
    (C_stub_constructor.generate_c_constructor ~ctx ~c_type:"GtkCursor"
       ~class_name:"Cursor" ctor)
    [
      "ocgtk_owner *owner = ml_owner_of_copy(arg2);";
      "gtk_cursor_new(Int_val(arg1), ml_owner_ptr(owner))";
      "CAMLreturn(ml_check_constructed(ml_hold_owner(GtkCursor_adopt_to_ml(obj), \
       owner), \"gtk_cursor_new\"));";
    ]

let test_requires () =
  Helpers.check_contains
    (record_stub "(method advance (requires page))" "Cursor" "advance")
    [
      "if (GtkCursor_val(self)->page == NULL)";
      "caml_invalid_argument(\"gtk_advance: the page of the GtkCursor is \
       NULL\");";
    ]

let test_kept_object () =
  let overrides = "(record Cursor (keeps_alive get_page))" in
  let ctx = load_ok overrides in
  Helpers.check_contains
    (Gir_gen_lib.Generate.C_stub_record.generate_record_c_code ~ctx
       (record ctx "Cursor"))
    [
      "static gpointer GtkCursor_kept_object(gconstpointer record)";
      "return gtk_cursor_get_page(ptr);";
      "return \
       ml_keep_object(ml_gir_record_val_ptr_with_type(gtk_cursor_get_type(), \
       ptr), GtkCursor_kept_object(ptr));";
      "g_boxed_copy(gtk_cursor_get_type(), ptr)), GtkCursor_kept_object(ptr));";
    ];
  let stub name =
    record_stub "(keeps_alive get_page)" "Cursor" name |> fun code ->
    Helpers.string_contains code
      "ml_share_kept_object(self, arg1, GtkCursor_kept_object)"
  in
  check Alcotest.bool "assign" true (stub "assign");
  check Alcotest.bool "advance" false (stub "advance")

let test_no_override () =
  let code = page_stub "(method find (version \"4.2\"))" "cursor" in
  check Alcotest.bool "no owner" false (Helpers.string_contains code "owner")

let test_refused () =
  List.iter
    (fun (reason, overrides, expected) ->
      match load overrides with
      | Error (Override_without_effect { subject; _ }) ->
          check Alcotest.string reason expected subject
      | Error error -> Alcotest.fail (Loader.format_error error)
      | Ok _ -> Alcotest.failf "%s was accepted" reason)
    [
      ( "a result that isn't a record",
        "(record Book (method size (borrows_from self)))",
        "Book.size" );
      ( "a function that can fail",
        "(record Book (method try_cursor (borrows_from self)))",
        "Book.try_cursor" );
      ( "a copy of an object",
        "(class Page (method cursor (borrows_from self copy)))",
        "Page.cursor" );
      ( "a string without copy",
        "(class Page (method find (borrows_from text)))",
        "Page.find" );
      ( "a string that may be missing",
        "(class Page (method find (borrows_from hint copy)))",
        "Page.find" );
      ( "a parameter that isn't there",
        "(class Page (method find (borrows_from nothing copy)))",
        "Page.find" );
      ( "self in a constructor",
        "(record Cursor (constructor new (borrows_from self)))",
        "Cursor.new" );
      ( "a kept object that is a number",
        "(record Cursor (keeps_alive advance))",
        "Cursor" );
      ( "a kept object without a method",
        "(record Cursor (keeps_alive nothing))",
        "Cursor" );
      ( "a required field that isn't a pointer",
        "(record Cursor (method advance (requires index)))",
        "Cursor.advance" );
      ( "a required field on a class",
        "(class Page (method cursor (requires page)))",
        "Page.cursor" );
    ]

let tests =
  let case name f = Alcotest.test_case name `Quick f in
  [
    case "Method of an object" test_object;
    case "List of records" test_list;
    case "Copy of a record" test_copied_record;
    case "Copy of a string" test_copied_string;
    case "Constructor" test_constructor;
    case "Required field" test_requires;
    case "Kept object" test_kept_object;
    case "No override" test_no_override;
    case "Overrides that don't fit" test_refused;
  ]
