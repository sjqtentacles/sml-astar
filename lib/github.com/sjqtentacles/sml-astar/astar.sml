(* astar.sml
   A* pathfinding algorithm.

   The open set is a sorted list of (f, g, node, path) entries, kept in
   ascending f-score order.  O(n) per insert but correct and simple for the
   small grids used in the test suite.

   The closed set is a list of (node, g) for the expanded nodes, g being the
   cost each was expanded with.  A node is expanded again only when it is
   reached at a lower cost, which happens when the heuristic is admissible but
   not consistent.  Costs are never negative, so going round a cycle cannot
   lower g; the open set of a finite graph therefore drains to [] when the goal
   is unreachable, and we return NONE. *)

structure AStar : ASTAR =
struct

  exception NegativeCost

  (* Insert entry into open set sorted ascending by f-score. *)
  fun insertSorted (entry as (f : real, _, _, _)) [] = [entry]
    | insertSorted (entry as (f : real, _, _, _)) ((x as (fx, _, _, _)) :: rest) =
        if f <= fx then entry :: x :: rest
        else x :: insertSorted entry rest

  fun find neighbors heuristic eq start goal =
    let
      (* already expanded at a cost no higher than g *)
      fun settled node g closed =
        List.exists (fn (n, gn) => eq n node andalso gn <= g) closed

      val startH = heuristic start goal
      val initial = [(startH, 0.0, start, [(start, 0.0)])]

      (* closed: (node, g) for the nodes already expanded *)
      fun loop [] _ = NONE
        | loop ((_, g, node, path) :: rest) closed =
            if eq node goal
            then SOME path
            else if settled node g closed
            then loop rest closed
            else
              let
                val closed' = (node, g) :: List.filter (fn (n, _) => not (eq n node)) closed
                fun expand (nbr, cost) =
                  let
                    val gNew = if cost >= 0.0 then g + cost else raise NegativeCost
                  in
                    if settled nbr gNew closed'
                    then NONE
                    else
                    let
                      val hNew = heuristic nbr goal
                      val fNew = gNew + hNew
                    in
                      SOME (fNew, gNew, nbr, path @ [(nbr, gNew)])
                    end
                  end
                val newEntries = List.mapPartial expand (neighbors node)
                val open' =
                  List.foldl (fn (e, acc) => insertSorted e acc) rest newEntries
              in
                loop open' closed'
              end
    in
      loop initial []
    end

end
