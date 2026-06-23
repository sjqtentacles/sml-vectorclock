(* test_merge.sml -- merge is the componentwise least upper bound.

   For every node, `merge a b` takes the max of a's and b's counters, so the
   result dominates (>= under happens-before) both inputs. We verify both the
   componentwise max directly and the lattice property via `compare`: the merge
   is After-or-Equal to each input. *)

structure MergeTests =
struct
  open Support
  structure V = VectorClock

  (* compare result must be After or Equal (i.e. >= the given input). *)
  fun isUpperBound (m, x) =
    case V.compare m x of
        V.After => true
      | V.Equal => true
      | _       => false

  fun run () =
    let
      val () = Harness.section "merge: componentwise max"
      val a = fromList [("a", 3), ("b", 1)]
      val b = fromList [("a", 1), ("b", 2), ("c", 5)]
      val m = V.merge a b
      val () = Harness.checkInt "merge a = max(3,1) = 3" (3, V.get m "a")
      val () = Harness.checkInt "merge b = max(1,2) = 2" (2, V.get m "b")
      val () = Harness.checkInt "merge c = max(0,5) = 5" (5, V.get m "c")
      val () = Harness.checkInt "merge leaves absent node 0" (0, V.get m "d")

      val () = Harness.section "merge: identities"
      val () = checkOrd "merge with empty is Equal to self"
                 (V.Equal, V.compare (V.merge a V.empty) a)
      val () = checkOrd "merge is commutative"
                 (V.Equal, V.compare (V.merge a b) (V.merge b a))
      val () = checkOrd "merge is idempotent"
                 (V.Equal, V.compare (V.merge a a) a)

      val () = Harness.section "merge: least upper bound"
      (* The merge must be >= both inputs (After-or-Equal under compare). *)
      val () = Harness.check "merge >= a" (isUpperBound (m, a))
      val () = Harness.check "merge >= b" (isUpperBound (m, b))

      (* For two concurrent clocks, the merge strictly dominates both. *)
      val p = fromList [("a", 2), ("b", 1)]
      val q = fromList [("a", 1), ("b", 2)]
      val pq = V.merge p q
      val () = checkOrd "merge of concurrent After p" (V.After, V.compare pq p)
      val () = checkOrd "merge of concurrent After q" (V.After, V.compare pq q)
      val () = Harness.checkInt "merged a = 2" (2, V.get pq "a")
      val () = Harness.checkInt "merged b = 2" (2, V.get pq "b")
      (* p and q were concurrent; the merge resolves the divergence. *)
      val () = checkOrd "p and q were Concurrent" (V.Concurrent, V.compare p q)
    in
      ()
    end
end
