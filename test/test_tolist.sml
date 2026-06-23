(* test_tolist.sml -- `toList` is a deterministic, node-sorted projection.

   Determinism is the whole point: regardless of the order in which nodes were
   ticked, `toList` returns the (node, counter) pairs sorted ascending by node
   id, and omits nodes that are still at zero. *)

structure ToListTests =
struct
  open Support
  structure V = VectorClock

  fun run () =
    let
      val () = Harness.section "toList: empty"
      val () = checkPairList "empty -> []" ([], V.toList V.empty)

      val () = Harness.section "toList: sorted by node id"
      (* Ticked out of alphabetical order; toList must still sort by node. *)
      val c = fromList [("c", 3), ("a", 1), ("b", 2)]
      val () = checkPairList "sorted ascending by node"
                 ([("a", 1), ("b", 2), ("c", 3)], V.toList c)

      (* Insertion order must not affect the output: a permutation of the same
         ticks yields the identical list. *)
      val c2 = fromList [("b", 2), ("c", 3), ("a", 1)]
      val () = checkPairList "permuted ticks -> same list"
                 (V.toList c, V.toList c2)

      val () = Harness.section "toList: omits zero counters"
      (* A node never ticked is absent (no spurious 0 entries). *)
      val d = fromList [("x", 1), ("z", 4)]
      val () = checkPairList "only non-zero nodes appear"
                 ([("x", 1), ("z", 4)], V.toList d)

      val () = Harness.section "toList: round-trips with get"
      val () = Harness.checkInt "get matches toList for a" (1, V.get c "a")
      val () = Harness.checkInt "get matches toList for c" (3, V.get c "c")
    in
      ()
    end
end
