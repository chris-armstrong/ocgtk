(** Dependency analysis and module ordering for GIR code generation.

    This module computes strongly-connected components (SCCs) of the
    inter-entity dependency graph and groups entities into module groups. A
    single entity with no cyclic dependencies becomes a [Single] group, while a
    cycle of mutually-dependent entities becomes a [Cycle] group. *)

open Types

(** A module group is either a single entity or a cycle of mutually dependent
    entities. *)
type module_group = Single of entity | Cycle of entity list

val compute_module_groups :
  generation_context -> entity list -> module_group list per_layer
(** [compute_module_groups ctx entities] computes the SCC-based module groups of
    [entities] in context [ctx], for each layer. The layer 2 groups hold only
    the classes and interfaces: layer 2 names a record by its layer 1 type, so
    classes never depend on a layer 2 record module and records take no part in
    a cycle. *)

val create_module_groups_table :
  module_group list per_layer -> (string, string) Hashtbl.t per_layer
(** [create_module_groups_table groups] maps each class name to the module name
    of the group it belongs to, for each layer. *)

val is_cyclic_group : module_group -> bool
(** [is_cyclic_group group] returns [true] if [group] is a [Cycle]. *)

val entities_of_group : module_group -> entity list
(** [entities_of_group group] returns the list of entities contained in [group].
*)

val module_name_of_group : module_group -> string
(** [module_name_of_group group] returns the OCaml module name for [group]. *)
