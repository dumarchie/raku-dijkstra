unit module EdgeGen;

sub generate-edges(
    :@vertices = ('A'..'F'),
    Int :$edges = 10,
    Int :$seed,
    --> List
) is export {
    die "at least one vertex label is required" unless @vertices.elems;

    # Unseeded means non-deterministic, like scikit-learn's random_state=None.
    srand($seed) if $seed.defined;

    my @edges;
    for ^$edges {
        @edges.push: (
            @vertices.roll,
            @vertices.roll,
            (^10).roll,
        );
    }
    @edges.List;
}
