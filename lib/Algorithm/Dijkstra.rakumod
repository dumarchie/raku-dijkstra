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
