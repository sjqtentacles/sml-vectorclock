(* vectorclock.sig

   Vector clocks for causal ordering in distributed systems. A vector clock
   maps node identifiers (strings here) to monotonically increasing integer
   counters; comparing two clocks recovers the Lamport happens-before relation
   (and its negation, concurrency).

   Everything is built on Basis-library `string`/`int` only -- no FFI, no IO,
   no wall-clock, no randomness, no threads -- so the structure is pure and
   behaves byte-identically under MLton and Poly/ML. `toList` is sorted by node
   id so that every observable output is deterministic.

   Semantics:
     - `empty` is the all-zero clock (every absent node reads as 0).
     - `tick c n` increments node `n`'s counter by one, leaving all others
       unchanged; it is the only way a counter advances.
     - `merge a b` is the componentwise maximum (the least upper bound in the
       lattice of clocks): it is >= both inputs under `compare`.
     - `compare a b` is the happens-before relation:
         `Before`     a -> b  (a strictly precedes b; a <= b and a <> b)
         `After`      b -> a  (b strictly precedes a)
         `Equal`      a = b componentwise
         `Concurrent` neither precedes the other
       `compare` is a partial order: `Before` is transitive. *)

signature VECTOR_CLOCK =
sig
  (* A vector clock: an abstract map from node id to counter. Absent nodes
     read as 0. *)
  type t

  (* The result of comparing two clocks under happens-before. *)
  datatype ord = Before | After | Concurrent | Equal

  (* The all-zero clock. *)
  val empty : t

  (* `tick c n` increments node `n`'s counter by one. *)
  val tick : t -> string -> t

  (* Componentwise maximum (least upper bound). *)
  val merge : t -> t -> t

  (* Happens-before relation between two clocks. *)
  val compare : t -> t -> ord

  (* `get c n` is node `n`'s counter (0 if absent). *)
  val get : t -> string -> int

  (* All (node, counter) pairs with a non-zero counter, sorted by node id for
     deterministic output. *)
  val toList : t -> (string * int) list
end
