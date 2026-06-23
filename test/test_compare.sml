(* test_compare.sml -- the happens-before relation and its properties.

   `compare a b` returns:
     Equal       identical clocks
     Before      a -> b (a happened before b)
     After       b -> a
     Concurrent  neither precedes the other

   The headline properties verified here:
     - Equal for identical clocks (reflexive).
     - Before/After are duals (compare a b = Before  <=>  compare b a = After).
     - Before is transitive: a<b and b<c  =>  a<c.
     - Concurrent events (each node ahead on a different component) are
       detected as Concurrent. *)

structure CompareTests =
struct
  open Support
  structure V = VectorClock

  fun run () =
    let
      val () = Harness.section "compare: Equal"
      val () = checkOrd "empty = empty" (V.Equal, V.compare V.empty V.empty)
      val c = fromList [("a", 2), ("b", 1)]
      (* Rebuild the same clock independently; structural, not pointer, equal. *)
      val c' = fromList [("b", 1), ("a", 2)]
      val () = checkOrd "identical clocks are Equal" (V.Equal, V.compare c c')

      val () = Harness.section "compare: Before / After"
      val a = V.tick V.empty "a"            (* {a:1}        *)
      val b = V.tick a "a"                  (* {a:2}        *)
      val () = checkOrd "{a:1} Before {a:2}" (V.Before, V.compare a b)
      val () = checkOrd "{a:2} After {a:1}"  (V.After,  V.compare b a)
      (* Adding a brand-new node also strictly advances the clock. *)
      val ab = V.tick a "b"                 (* {a:1,b:1}    *)
      val () = checkOrd "{a:1} Before {a:1,b:1}" (V.Before, V.compare a ab)
      val () = checkOrd "{a:1,b:1} After {a:1}"  (V.After,  V.compare ab a)

      val () = Harness.section "compare: transitivity of Before"
      val t1 = fromList [("a", 1)]                       (* {a:1}            *)
      val t2 = fromList [("a", 2), ("b", 1)]             (* {a:2,b:1}        *)
      val t3 = fromList [("a", 3), ("b", 2), ("c", 1)]   (* {a:3,b:2,c:1}    *)
      val () = checkOrd "t1 Before t2" (V.Before, V.compare t1 t2)
      val () = checkOrd "t2 Before t3" (V.Before, V.compare t2 t3)
      (* The property under test: a<b and b<c imply a<c. *)
      val () = checkOrd "t1 Before t3 (transitive)" (V.Before, V.compare t1 t3)
      val () = checkOrd "t3 After t1 (transitive dual)" (V.After, V.compare t3 t1)

      val () = Harness.section "compare: Concurrent"
      (* p is ahead on "a"; q is ahead on "b"; neither dominates. *)
      val p = fromList [("a", 1)]
      val q = fromList [("b", 1)]
      val () = checkOrd "{a:1} Concurrent {b:1}" (V.Concurrent, V.compare p q)
      val () = checkOrd "{b:1} Concurrent {a:1}" (V.Concurrent, V.compare q p)
      (* Classic divergence: shared prefix, then each ticks a private node. *)
      val base = fromList [("a", 1)]
      val left  = V.tick base "b"           (* {a:1,b:1} *)
      val right = V.tick base "c"           (* {a:1,c:1} *)
      val () = checkOrd "diverged clocks are Concurrent"
                 (V.Concurrent, V.compare left right)
      (* One ahead on a, the other ahead on b -- mutually incomparable. *)
      val m1 = fromList [("a", 2), ("b", 1)]
      val m2 = fromList [("a", 1), ("b", 2)]
      val () = checkOrd "{a:2,b:1} Concurrent {a:1,b:2}"
                 (V.Concurrent, V.compare m1 m2)
    in
      ()
    end
end
