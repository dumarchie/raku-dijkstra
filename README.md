NAME
====

Algorithm::Dijkstra - Single-source shortest paths for weighted graphs

SYNOPSIS
========

    use Algorithm::Dijkstra;

    my $graph = graph(edges => [
        ('A', 'B', 1),
        ('B', 'C', 2),
        ('A', 'C', 4),
    ]);

    my $path = shortest-paths($graph, 'A');
    say $path<C>;       # OUTPUT: «B => 3␤»
    say $path<C>.value; # OUTPUT: «3␤»

    my %distances = shortest-distances($graph, 'A');
    say %distances<C>; # OUTPUT: «3␤»

DESCRIPTION
===========

Module `Algorithm::Dijkstra` implements a weighted graph and routines that find the shortest distance from one source vertex to every other reachable vertex. Arc weights must be non-negative.

The graph is undirected: adding an edge between two distinct vertices adds an arc in each direction. Both routines use a min-heap as their priority queue. Both store a tentative distance as soon as a shorter route is found and discard stale heap entries when they are popped, so their tables can hold distances that are later improved; the first entry popped for a vertex is its final distance. `shortest-paths` stores the predecessor on the route that produced the distance alongside it, and `shortest-distances` stores the distance alone.

The result is a `Hash` containing only the vertices reachable from the source; the source itself is always present with distance zero.

EXPORTS
=======

    use Algorithm::Dijkstra <&graph &shortest-paths &shortest-distances>;

The following symbols in the `Algorithm::Dijkstra` namespace are all exported by default. To import specific symbols only, provide a list of symbol names to `use`.

sub graph
---------

Defined as:

    sub graph(:@edges!)

Constructs a graph from a list of `(u, v, w)` triples, each an undirected edge of weight `w`. The `edges` argument is mandatory. This is a convenience routine for constructing a graph that implements the graph API described below.

sub shortest-paths
------------------

Defined as:

    sub shortest-paths($graph, $source --> Hash)

Returns a hash mapping every vertex reachable from `$source` to a pair holding the predecessor on its shortest path and its shortest distance, in that order: the predecessor is the pair's key (`.key`) and the distance its value (`.value`). `$graph` is a graph made by `graph`. Vertices that cannot be reached are absent, and the source is always present with distance zero and an undefined predecessor (`Nil`).

sub shortest-distances
----------------------

Defined as:

    sub shortest-distances($graph, $source --> Hash)

Returns a hash mapping every vertex reachable from `$source` to its shortest distance in `$graph`, without predecessors. `$graph` is a graph made by `graph`. It runs the same search as `shortest-paths`, relaxing an arc only when it lowers the distance known for the arc's target, and records no path tree. Vertices that cannot be reached are absent, and the source is always present with distance zero.

GRAPH API
=========

This section documents the methods provided by the graph returned by `graph`.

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

