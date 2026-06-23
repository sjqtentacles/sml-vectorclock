(* demo.sml

   A tour of `sml-vectorclock` that replays a small deterministic distributed
   scenario: three nodes (alice, bob, carol) generate events, two of them
   diverge concurrently, and a merge reconciles the histories. Every line is a
   pure function of the clock values, so the output is byte-identical across
   MLton and Poly/ML.

   Build and run with `make example`. *)

structure V = VectorClock

fun line s = print (s ^ "\n")

(* Render a clock as its sorted (node, counter) projection, e.g. {alice:2,bob:1}. *)
fun showClock c =
  "{" ^ String.concatWith ","
          (List.map (fn (n, k) => n ^ ":" ^ Int.toString k) (V.toList c))
      ^ "}"

fun showOrd V.Before     = "Before (happens-before)"
  | showOrd V.After      = "After"
  | showOrd V.Concurrent = "Concurrent"
  | showOrd V.Equal      = "Equal"

val () = line "=== sml-vectorclock demo ======================================"
val () = line ""

(* ---- a causal chain on a single node, then a message to another ---- *)
val () = line "Causal history"
val a0 = V.empty
val a1 = V.tick a0 "alice"           (* alice event 1                 *)
val a2 = V.tick a1 "alice"           (* alice event 2                 *)
val () = line ("  alice after 2 events       = " ^ showClock a2)

(* bob receives alice's clock (merge) then does local work. *)
val b1 = V.tick (V.merge V.empty a2) "bob"
val () = line ("  bob after recv(alice)+tick = " ^ showClock b1)
val () = line ("  compare alice2 b1          = " ^ showOrd (V.compare a2 b1)
               ^ "   (alice2 -> b1)")
val () = line ""

(* ---- concurrent divergence ---- *)
val () = line "Concurrent divergence (no message between them)"
val base = V.tick V.empty "alice"        (* shared prefix {alice:1}   *)
val left  = V.tick base "bob"            (* {alice:1,bob:1}           *)
val right = V.tick base "carol"          (* {alice:1,carol:1}         *)
val () = line ("  left  (alice,bob)          = " ^ showClock left)
val () = line ("  right (alice,carol)        = " ^ showClock right)
val () = line ("  compare left right         = " ^ showOrd (V.compare left right))
val () = line ""

(* ---- merge reconciles the two histories ---- *)
val () = line "Merge (componentwise least upper bound)"
val merged = V.merge left right
val () = line ("  merge(left,right)          = " ^ showClock merged)
val () = line ("  compare merged left        = " ^ showOrd (V.compare merged left))
val () = line ("  compare merged right       = " ^ showOrd (V.compare merged right))
val () = line ("  get alice / bob / carol    = "
               ^ Int.toString (V.get merged "alice") ^ " / "
               ^ Int.toString (V.get merged "bob")   ^ " / "
               ^ Int.toString (V.get merged "carol"))
val () = line ""
val () = line "==============================================================="
