use lib 'lib';
use lib 'benchmark/lib';

use Algorithm::Dijkstra <Graph &shortest-paths>;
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
    # %paths would copy every entry into a new, Str-keyed hash first.
    my $start = now;
    my $paths = shortest-paths($graph, $source);
    my $elapsed = (now - $start) * 1000;

    printf "shortest-paths: %d reached, %.2fms\n",
        $paths.elems, $elapsed;
}
