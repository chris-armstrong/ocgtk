# Comments and Documentation

## Succinct Comments

- Method and type comments must be succinct. State what the code does, not the history of how it came to be.

## Module Comments

The comment at the top of a module is written for someone who has never seen the
module or the code around it. Write it in this order:

1. **What it is**: one short sentence that assumes no context. Say what kind of
   code this is. A module of the generator generates or analyses something, so
   don't describe the C or OCaml code that it generates as if the module were
   that code.
2. **Usage**: who calls it, when, and which functions they start with.
3. **Contents**: the ideas a reader needs to follow the rest of the module.
4. **Caveats and exclusions**: what it doesn't cover, and where that is handled.

Leave out a part that has nothing to say. Don't open with a definition of the
data, a detail of the implementation, or a term that is explained further down.

```ocaml
(* Bad: starts in the middle, and seems to describe C code *)
(** The lengths that a C function expects of its array parameters. *)

(* Good: says what the module does before anything else *)
(** Generates the C code that gives a C function the lengths of its array
    arguments.

    The generators of method and constructor stubs call {!of_parameters} ... *)
```

When you review a module comment, read its first sentence on its own. If it
doesn't tell a newcomer what the module is for, ask for a rewrite.

## Keep Comments Up to Date

- When modifying code, check that adjacent comments and documentation are still accurate. Out-of-date comments are worse than no comments.

## No Ephemeral References

- Comments must not reference stages, phases, sprints, planning documents, meeting notes, or any other ephemeral artifact. Comments must remain meaningful without access to external plans or documents that may change or disappear.
