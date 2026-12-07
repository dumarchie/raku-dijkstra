NAME
====

Algorithm::Dijkstra - Single-source shortest paths for weighted graphs

SYNOPSIS
========

    use Algorithm::Dijkstra;

    my $graph = Graph.new: :edges[
        ('A', 'B', 1),
        ('B', 'C', 2),
        ('A', 'C', 4),
    ];

    my %dist = shortest-paths($graph, 'A');
    say %dist<C>; # OUTPUT: «3␤»

    my %tree = shortest-paths($graph, 'A', :with-prev);
    say %tree<C>; # OUTPUT: «(3 B)␤»

DESCRIPTION
===========

Module `Algorithm::Dijkstra` implements a weighted graph and a `shortest-paths` routine that finds the shortest distance from one source vertex to every other reachable vertex. Arc weights must be non-negative.

The graph is undirected: adding an edge between two distinct vertices adds an arc in each direction. The routine uses a min-heap as its priority queue and lazy deletion: a vertex may be pushed several times as shorter distances are found, and entries that no longer match the best known distance are skipped when they are popped.

The result is a `Map` containing only the vertices reachable from the source; the source itself is always present with distance zero.

EXPORTS
=======

    use Algorithm::Dijkstra <Graph &shortest-paths>;

The following symbols in the `Algorithm::Dijkstra` namespace are all exported by default. To import specific symbols only, provide a list of symbol names to `use`.

class Graph
-----------

    class Graph { }

A weighted undirected graph. See the Graph API section below.

sub shortest-paths
------------------

Defined as:

    sub shortest-paths(Graph $graph, $source, Bool() :$with-prev --> Map)

Returns a `Map` from every vertex reachable from `$source` to its shortest distance in `$graph`. Vertices that cannot be reached are absent, and the source is always present with distance zero.

If `$with-prev` is true, each value is a two-element list holding the distance and the predecessor on a shortest path. The predecessor of the source is undefined (`Any`).

GRAPH API
=========

This section documents the methods provided by class `Graph`.

method adjacency
----------------

Defined as:

    method adjacency($vertex)

Returns a `Seq` of pairs that map each neighbor of `$vertex` to the weight of the arc leading to it. The `Seq` is empty if `$vertex` has no arcs.

method add-edges
----------------

Defined as:

    method add-edges(@edges)

Adds each `(u, v, w)` triple as an undirected edge of weight `w` and returns the graph. An edge from a vertex to itself is stored once.

method new
----------

Defined as:

    method new(:@edges)

Constructs a graph from a list of `(u, v, w)` triples. The `edges` argument is mandatory.

SEE ALSO
========

  * [Dijkstra's algorithm - Wikipedia](https://en.wikipedia.org/wiki/Dijkstra%27s_algorithm)

  * [BinaryHeap](https://github.com/dumarchie/raku-binaryheap)

AUTHOR
======

Peter du Marchie van Voorthuysen

Source can be located at: https://github.com/dumarchie/raku-dijkstra

COPYRIGHT AND LICENSE
=====================

Copyright 2026 Peter du Marchie van Voorthuysen

This library is free software; you can redistribute it and/or modify it under the terms of the Artistic License 2.0.

