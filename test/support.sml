(* support.sml -- shared helpers for the sml-vectorclock tests.

   Vector clocks are exact integer structures, so every assertion is structural
   equality -- no epsilon is needed (unlike the float-heavy sml-stats suite).
   These helpers render the library's `ord` datatype and the `(string * int)
   list` shape of `toList` so failures print a readable diff. *)

structure Support =
struct
  structure V = VectorClock

  fun ordToString VectorClock.Before     = "Before"
    | ordToString VectorClock.After      = "After"
    | ordToString VectorClock.Concurrent = "Concurrent"
    | ordToString VectorClock.Equal      = "Equal"

  (* Build a clock by ticking node `n` exactly `k` times from `c`. *)
  fun tickN c (n, 0) = c
    | tickN c (n, k) = tickN (V.tick c n) (n, k - 1)

  (* Build a clock from a (node, count) association list. *)
  fun fromList pairs =
    List.foldl (fn ((n, k), c) => tickN c (n, k)) V.empty pairs

  fun checkOrd name (expected, actual) =
    Harness.check name (expected = actual)

  (* `toList` yields `(string * int) list`; the harness's `checkEq` compares
     them structurally and `''a` equality covers this tuple-of-equality-types. *)
  fun checkPairList name (expected, actual) =
    Harness.checkEq name (expected, actual)
end
