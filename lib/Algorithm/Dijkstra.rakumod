unit module Algorithm::Dijkstra;

class Graph is export {
    has @.edges;

    # Adjacency is not built yet.
    method neighbors($vertex) { () }
}
