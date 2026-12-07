# The EXPORT sub must be defined outside the module scope
sub EXPORT(**@keys) {
    my %EXPORT = ::('Algorithm::Dijkstra').WHO;
    if my @missing = @keys.grep({ %EXPORT{$_}:!exists }) {
        die "Trying to import from 'Algorithm::Dijkstra', "
          ~ "but the following symbols are not exported: "
          ~ @missing.join(", ");
    }
    Map.new(@keys.map({ $_ => %EXPORT{$_} }))
}

unit module Algorithm::Dijkstra;

use BinaryHeap <&min-heap>;

class Graph is export {
    has %!adj;

    proto method new(|) {*}
    multi method new(:@edges!) {
        self.CREATE.add-edges(@edges);
    }

    method add-edges(@edges) {
        for @edges -> ($u, $v, $w) {
            %!adj{$u}.push: $v => $w;
            %!adj{$v}.push: $u => $w unless $u === $v;
        }
        self;
    }

    method adjacency($vertex) { %!adj{$vertex}.values }
}

# Single-source shortest paths for non-negative arc weights.
our sub shortest-paths(Graph $graph, $source, Bool() :$with-prev --> Map) is export {
    my %dist is default(Inf);
    %dist{$source} = 0;

    my %prev;

    my $heap = min-heap(*.value cmp *.value);
    $heap.push($source => 0);

    while $heap {
        my $entry = $heap.pop;
        my $u = $entry.key;
        my $d = $entry.value;
        next if $d > %dist{$u};          # stale lazy-deletion entry

        for $graph.adjacency($u) -> $edge {
            my $v = $edge.key;
            my $w = $edge.value;
            my $nd = $d + $w;
            next unless $nd < %dist{$v};
            %dist{$v} = $nd;
            %prev{$v} = $u;
            $heap.push($v => $nd);
        }
    }

    # Vertices never reached are absent from the result.
    $with-prev
      ?? %dist.map({ .key => (.value, %prev{.key}) }).Map
      !! %dist;
}

=begin pod

=head1 NAME

Algorithm::Dijkstra - Single-source shortest paths for weighted graphs

=head1 SYNOPSIS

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

=head1 DESCRIPTION

Module C<Algorithm::Dijkstra> implements a weighted graph and a
C<shortest-paths> routine that finds the shortest distance from one source
vertex to every other reachable vertex. Arc weights must be non-negative.

The graph is undirected: adding an edge between two distinct vertices adds an
arc in each direction. The routine uses a min-heap as its priority queue and
lazy deletion: a vertex may be pushed several times as shorter distances are
found, and entries that no longer match the best known distance are skipped
when they are popped.

The result is a C<Map> containing only the vertices reachable from the source;
the source itself is always present with distance zero.

=head1 EXPORTS

    use Algorithm::Dijkstra <Graph &shortest-paths>;

The following symbols in the C<Algorithm::Dijkstra> namespace are all exported
by default. To import specific symbols only, provide a list of symbol names to
C<use>.

=head2 class Graph

    class Graph { }

A weighted undirected graph. See the Graph API section below.

=head2 sub shortest-paths

Defined as:

    sub shortest-paths(Graph $graph, $source, Bool() :$with-prev --> Map)

Returns a C<Map> from every vertex reachable from C<$source> to its shortest
distance in C<$graph>. Vertices that cannot be reached are absent, and the
source is always present with distance zero.

If C<$with-prev> is true, each value is a two-element list holding the distance
and the predecessor on a shortest path. The predecessor of the source is
undefined (C<Any>).

=head1 GRAPH API

This section documents the methods provided by class C<Graph>.

=head2 method adjacency

Defined as:

    method adjacency($vertex)

Returns a C<Seq> of pairs that map each neighbor of C<$vertex> to the weight of
the arc leading to it. The C<Seq> is empty if C<$vertex> has no arcs.

=head2 method add-edges

Defined as:

    method add-edges(@edges)

Adds each C<(u, v, w)> triple as an undirected edge of weight C<w> and returns
the graph. An edge from a vertex to itself is stored once.

=head2 method new

Defined as:

    method new(:@edges)

Constructs a graph from a list of C<(u, v, w)> triples. The C<edges> argument
is mandatory.

=head1 SEE ALSO

=item L<Dijkstra's algorithm - Wikipedia|https://en.wikipedia.org/wiki/Dijkstra%27s_algorithm>

=item L<BinaryHeap|https://github.com/dumarchie/raku-binaryheap>

=head1 AUTHOR

Peter du Marchie van Voorthuysen

Source can be located at: https://github.com/dumarchie/raku-dijkstra

=head1 COPYRIGHT AND LICENSE

Copyright 2026 Peter du Marchie van Voorthuysen

This library is free software; you can redistribute it and/or modify it under
the terms of the Artistic License 2.0.

=end pod
