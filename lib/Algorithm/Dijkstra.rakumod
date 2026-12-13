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

use BinaryHeap <GenHeap>;

# Offers are (vertex, distance) pairs. Composing GenHeap once with a value
# comparator avoids re-parameterizing the min-heap factory on every call.
my class OfferHeap does GenHeap[*.value < *.value] { }

class Graph is export {
    has %!adj{Mu};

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
#
# %path maps every reached vertex to a (predecessor => distance) pair.  It is
# written during relaxation, before a vertex is popped, so its distance is a
# tentative best candidate, not necessarily the final distance: a value may
# still be lowered.  Each improving relaxation stores the new pair and pushes a
# new offer.  When an offer is popped it is either the best candidate for that
# vertex (and therefore final) or an older, larger offer left behind by a later
# improvement.  Comparing it with %path{$target}.value discards the latter.  This
# is Dijkstra's relaxation step with decrease-key replaced by lazy deletion.
#
# The default pair (predecessor Nil, distance Inf) treats an unreached vertex as
# infinitely far away without storing an entry for it.
#
# Keeping the predecessor next to the distance lets the routine return the path
# tree directly, with no second hash to merge at the end.
our sub shortest-paths(Graph $graph, $source --> Hash) is export {
    # Pair.new, not `Nil => 0`: the => operator stringifies an undefined key, so
    # `Nil => 0` would record the string "Nil" as the source's predecessor
    # instead of an undefined one.
    my %path{Mu} is default(Pair.new(Nil, Inf));
    %path{$source} = Pair.new(Nil, 0);

    my $heap = OfferHeap.new;
    $heap.push($source => 0);

    for $heap.extract -> $offer {
        my $target := $offer.key;
        my $dist := $offer.value;
        next if $dist > %path{$target}.value;  # already settled by a smaller offer

        # Relax every arc out of $target: if reaching the next vertex through
        # $target is shorter than the best distance known for that vertex, lower
        # that distance, record the predecessor, and queue the improved offer.
        for $graph.adjacency($target) -> $arc {
            my $next := $arc.key;
            my $nd := $dist + $arc.value;
            next unless $nd < %path{$next}.value;

            %path{$next} = $target => $nd;
            $heap.push($next => $nd);
        }
    }

    # Vertices never reached are absent from the result.
    %path;
}

# Single-source shortest distances for non-negative arc weights.
#
# Unlike shortest-paths, there is no tentative distance table.  Each arc is
# offered with the distance of the route that produced it, unless its target is
# already settled, and the first offer popped for a vertex is final because the
# heap pops in non-decreasing order.  A vertex that has already been popped is
# skipped, so %dist holds only final distances and no predecessor is recorded.
our sub shortest-distances(Graph $graph, $source --> Hash) is export {
    my %dist{Mu};

    my $heap = OfferHeap.new;
    $heap.push($source => 0);

    for $heap.extract -> $offer {
        my $target := $offer.key;
        next if %dist{$target}:exists;  # already settled by a smaller offer

        my $dist := $offer.value;
        %dist{$target} = $dist;

        # Relax every arc out of the settled vertex.  A target that is already
        # settled has a final distance, so no route through this vertex can
        # undercut it and the offer would only be discarded when popped.  Other
        # targets may still be offered repeatedly; the smallest wins.
        for $graph.adjacency($target) -> $arc {
            $target := $arc.key;
            $heap.push($target => $dist + $arc.value)
              unless %dist{$target}:exists;
        }
    }

    %dist;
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

    my $path = shortest-paths($graph, 'A');
    say $path<C>;       # OUTPUT: «B => 3␤»
    say $path<C>.value; # OUTPUT: «3␤»

    my %distances = shortest-distances($graph, 'A');
    say %distances<C>; # OUTPUT: «3␤»

=head1 DESCRIPTION

Module C<Algorithm::Dijkstra> implements a weighted graph and routines that
find the shortest distance from one source vertex to every other reachable
vertex. Arc weights must be non-negative.

The graph is undirected: adding an edge between two distinct vertices adds an
arc in each direction. Both routines use a min-heap as their priority queue.
C<shortest-paths> stores a tentative distance and predecessor as soon as a
shorter route is found and discards stale heap entries when they are popped;
its path table can therefore hold distances that are later improved.
C<shortest-distances> stores a distance only when an entry is popped, so the
first entry popped for a vertex settles it and later entries for that vertex
are never offered: once a vertex is settled, arcs into it are skipped because
its distance is already final.

The result is a C<Hash> containing only the vertices reachable from the source;
the source itself is always present with distance zero.

=head1 EXPORTS

    use Algorithm::Dijkstra <Graph &shortest-paths &shortest-distances>;

The following symbols in the C<Algorithm::Dijkstra> namespace are all exported
by default. To import specific symbols only, provide a list of symbol names to
C<use>.

=head2 class Graph

    class Graph { }

A weighted undirected graph. See the Graph API section below.

=head2 sub shortest-paths

Defined as:

    sub shortest-paths(Graph $graph, $source --> Hash)

Returns a hash mapping every vertex reachable from C<$source> to a pair holding
the predecessor on its shortest path and its shortest distance, in that order:
the predecessor is the pair's key (C<.key>) and the distance its value
(C<.value>). Vertices that cannot be reached are absent, and the source is
always present with distance zero and an undefined predecessor (C<Nil>).

=head2 sub shortest-distances

Defined as:

    sub shortest-distances(Graph $graph, $source --> Hash)

Returns a hash mapping every vertex reachable from C<$source> to its shortest
distance in C<$graph>, without recording predecessors. Vertices that cannot be
reached are absent, and the source is always present with distance zero.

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
