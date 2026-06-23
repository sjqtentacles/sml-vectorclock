(* vectorclock.sml

   Implementation of `VECTOR_CLOCK`. A clock is represented as an association
   list of `(node, counter)` pairs kept *sorted ascending by node id* and
   carrying only *non-zero* counters. This canonical form makes the whole
   structure trivially deterministic:
     - `toList` is just the underlying list (already sorted, already pruned);
     - `compare` and `merge` are a single linear merge-walk over two sorted
       lists, with absent nodes treated as 0.

   Everything is Basis-library `string`/`int` only -- no FFI, no IO, no
   wall-clock, no randomness, no threads -- so results are identical under
   MLton and Poly/ML. *)

structure VectorClock :> VECTOR_CLOCK =
struct
  (* Invariant: sorted strictly ascending by node id, every counter > 0. *)
  type t = (string * int) list

  datatype ord = Before | After | Concurrent | Equal

  val empty : t = []

  fun get (c : t) n =
    case List.find (fn (k, _) => k = n) c of
        SOME (_, v) => v
      | NONE        => 0

  (* Insert/replace node `n` with value `v` (v > 0), preserving sort order. *)
  fun set (c : t) (n, v) =
    let
      fun go [] = [(n, v)]
        | go ((p as (k, _)) :: rest) =
            case String.compare (n, k) of
                LESS    => (n, v) :: p :: rest
              | EQUAL   => (n, v) :: rest
              | GREATER => p :: go rest
    in
      go c
    end

  fun tick c n = set c (n, get c n + 1)

  (* Componentwise maximum via a linear walk over the two sorted lists. *)
  fun merge (a : t) (b : t) : t =
    let
      fun go ([], ys) = ys
        | go (xs, []) = xs
        | go (xs as ((kx, vx) :: xs'), ys as ((ky, vy) :: ys')) =
            case String.compare (kx, ky) of
                LESS    => (kx, vx) :: go (xs', ys)
              | GREATER => (ky, vy) :: go (xs, ys')
              | EQUAL   => (kx, Int.max (vx, vy)) :: go (xs', ys')
    in
      go (a, b)
    end

  (* Walk both sorted lists, tracking whether `a` is ever strictly greater on
     some component (`aLt = false`/`bLt`) than `b` and vice versa. A node absent
     from one side counts as 0 there. *)
  fun compare (a : t) (b : t) : ord =
    let
      (* aGt: a exceeds b somewhere; bGt: b exceeds a somewhere. *)
      fun go (aGt, bGt) ([], []) = (aGt, bGt)
        | go (aGt, bGt) ((_, _) :: xs', []) = go (true, bGt) (xs', [])
        | go (aGt, bGt) ([], (_, _) :: ys') = go (aGt, true) ([], ys')
        | go (aGt, bGt) (xs as ((kx, vx) :: xs'), ys as ((ky, vy) :: ys')) =
            case String.compare (kx, ky) of
                (* a has a node b lacks: a > b on that component. *)
                LESS    => go (true, bGt) (xs', ys)
                (* b has a node a lacks: b > a on that component. *)
              | GREATER => go (aGt, true) (xs, ys')
              | EQUAL   =>
                  let
                    val aGt' = aGt orelse vx > vy
                    val bGt' = bGt orelse vy > vx
                  in go (aGt', bGt') (xs', ys') end
      val (aGt, bGt) = go (false, false) (a, b)
    in
      case (aGt, bGt) of
          (false, false) => Equal
        | (true,  false) => After       (* a dominates b: b -> a *)
        | (false, true ) => Before       (* b dominates a: a -> b *)
        | (true,  true ) => Concurrent
    end

  fun toList (c : t) = c
end
