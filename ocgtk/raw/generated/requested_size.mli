(* GENERATED CODE - DO NOT EDIT *)
(* RequestedSize: RequestedSize *)

(** Represents a request of a screen object in a given orientation.

    These are primarily used in container implementations when allocating a
    natural size for children. See [distribute_natural_allocation].

    Layer 2 code can use {!Ocgtk.Requested_size}, with the same [t]. *)

type t = {
  minimum_size : int;
      (** The minimum size needed for allocation in a given orientation *)
  natural_size : int;
      (** The natural size for allocation in a given orientation *)
}

val make : minimum_size:int -> natural_size:int -> t
(** A record with these fields. *)

(* Methods *)
