(** Rewrites or removes the parts of GTK's documentation that only make sense in
    C.

    [Doc_parse] calls this while it reads the documentation in a GIR file, and
    [Doc_render] and [Entity_doc] call it to write names as OCaml ones.

    It covers the constants [TRUE], [FALSE] and [NULL], primitive types such as
    [#gboolean], and sentences that tell C callers how to free a result or keep
    an argument.

    Names of functions, classes and other symbols are not handled here, because
    they need an index of every symbol. *)

open Doc_ast

val c_lit_of_name : string -> c_lit option
(** [Some] for ["TRUE"], ["FALSE"] and ["NULL"], the names that a [%NAME] sigil
    or a code span holding exactly the name stands for. *)

(** How a C primitive type reads in the bindings. *)
type c_prim_reading =
  | Ocaml_type of string  (** The OCaml type the generator binds it to. *)
  | Pointer
      (** [gpointer] and [gconstpointer] bind to no single type; they read as
          the word "pointer". *)

val ocaml_of_c_prim : string -> c_prim_reading option
(** The reading of a C primitive type name, from the generator's own primitive
    type table, so a doc names the type the signatures use. [None] for a name
    the table does not know. *)

val attach_null_phrases : inline list -> inline list
(** Folds the prose after a [Null] into it, at one level: nested inlines are
    left alone, since the parser applies it to each inline list it builds.
    Before ["-terminated"] or [" terminated"] the literal becomes the plain word
    ["null"]; before an error phrase ([" on error"], [" if an error occurred"],
    ...) it becomes [Null_on_error phrase], and the phrase leaves the following
    text. *)

val strip_ownership : block list -> block list * fallback list
(** Drops each sentence of a paragraph or list item that tells the caller to
    free a value, or to keep one that the function consumes (the ownership
    allowlist: "free(d) … with g_…", "use g_…free" or "use g_…unref",
    "unref(fed) … with", "this function consumes …", "not individually
    referenced", "…ref first"), one [Ownership_stripped] event per sentence
    naming the pattern. A sentence that only mentions a free function is kept. A
    paragraph or item left empty is removed, and a list left empty too. Code
    blocks and headings are never touched. A block with no matching sentence is
    returned unchanged. *)
