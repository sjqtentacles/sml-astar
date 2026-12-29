(* astar.sig
   Signatures for A* pathfinding, Dijkstra SSSP, and a graph abstraction. *)

signature GRAPH =
sig
  type node
  val neighbors : node -> (node * real) list
  val heuristic : node -> node -> real
  val eq        : node -> node -> bool
  val hash      : node -> int
end

signature ASTAR =
sig
  (* Raised when `neighbors` returns a cost that is negative or not a number. *)
  exception NegativeCost

  (* find neighbors heuristic eq start goal: a cheapest path with the cost from
     `start` at each node, or NONE.  The path is optimal if the heuristic is
     admissible (never more than the true remaining cost); it need not be
     consistent. *)
  val find : ('n -> ('n * real) list)
             -> ('n -> 'n -> real)
             -> ('n -> 'n -> bool)
             -> 'n -> 'n
             -> ('n * real) list option
end

signature DIJKSTRA =
sig
  (* Raised when `neighbors` returns a cost that is negative or not a number. *)
  exception NegativeCost

  val sssp : ('n -> ('n * real) list)
             -> ('n -> 'n -> bool)
             -> 'n
             -> ('n * real) list
end
