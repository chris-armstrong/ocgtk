(* Layer2_record — a record's module in the main library.

   A record has no layer 2 class: its layer 2 module has the same [t] as its
   layer 1 module, so a value from one layer works in the other. Most of these
   modules re-export the layer 1 module whole. When a function takes or returns
   a class or interface, the module wraps that function so that it uses the
   layer 2 class ([Text_iter.get_buffer] returns a [text_buffer_t]), and
   re-exports the rest. *)

open Types

val wraps_objects : ctx:generation_context -> entity -> bool
(** Whether some function of the record takes or returns a class or interface
    that has a layer 2 class, alone or in a list or array. *)

val generate_implementation : ctx:generation_context -> entity -> string
(** The record's [.ml] in the main library. *)

val generate_interface : ctx:generation_context -> entity -> string
(** The record's [.mli] in the main library. When no function is wrapped it is
    the layer 1 signature, with types equal to it. Otherwise it declares every
    function, so that the docs show one signature for each. *)
