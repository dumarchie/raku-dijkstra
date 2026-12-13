use lib 'lib';
use lib 'benchmark/lib';

use Algorithm::Dijkstra <Graph &shortest-distances>;
use EdgeGen;

constant VERTICES = 2**14;
constant EDGES    = 2**15;
constant SEED     = 42;

sub MAIN(
    Int :$vertices = VERTICES,
    Int :$edges    = EDGES,
    Int :$seed     = SEED,
    Int :$source   = 0,
) {
    my @edges = generate-edges(
        vertices => ^$vertices,
        edges    => $edges,
        seed     => $seed,
    );

    my $graph = Graph.new(:@edges);

    # A $-sigilled variable holds the returned hash as it is; assigning to a
    # %distances would copy every entry into a new, Str-keyed hash first.
    my $start = now;
    my $distances = shortest-distances($graph, $source);
    my $elapsed = (now - $start) * 1000;

    printf "shortest-distances: %d reached, %.2fms\n",
        $distances.elems, $elapsed;
}
