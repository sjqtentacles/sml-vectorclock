(* test_tick.sml -- `tick` advances exactly one node, by exactly one.

   These pin the fundamental invariant: ticking node "a" must leave every other
   node's counter untouched, and absent nodes read as 0. *)

structure TickTests =
struct
  open Support
  structure V = VectorClock

  fun run () =
    let
      val () = Harness.section "empty / get"
      val () = Harness.checkInt "empty reads 0 for any node" (0, V.get V.empty "a")
      val () = Harness.checkInt "empty reads 0 for another node" (0, V.get V.empty "z")

      val () = Harness.section "tick increments only that node"
      val a1 = V.tick V.empty "a"
      val () = Harness.checkInt "tick a -> a = 1" (1, V.get a1 "a")
      val () = Harness.checkInt "tick a leaves b = 0" (0, V.get a1 "b")

      val a2 = V.tick a1 "a"
      val () = Harness.checkInt "tick a twice -> a = 2" (2, V.get a2 "a")
      val () = Harness.checkInt "tick a twice leaves b = 0" (0, V.get a2 "b")

      (* Ticking a different node must not disturb the first. *)
      val ab = V.tick a2 "b"
      val () = Harness.checkInt "tick b leaves a = 2" (2, V.get ab "a")
      val () = Harness.checkInt "tick b -> b = 1" (1, V.get ab "b")

      (* A fresh tick on empty for one node does not create others. *)
      val () = Harness.checkInt "tick z leaves a = 0" (0, V.get (V.tick V.empty "z") "a")
    in
      ()
    end
end
