unit module EdgeGen;

sub generate-edges(
    :@vertices = ('A'..'F'),
    Int :$edges = 10,
    Int :$seed,
    --> List
) is export {
    die "at least one vertex label is required" unless @vertices.elems;

    # A seed is accepted for compatibility, but srand() is only best-effort:
    # it drives a thread-wide RNG shared with hash randomization and VM
    # internals, so the stream is not reproducible (rakudo#5074).
    if $seed.defined {
        warn "seeded generation is not reproducible (rakudo#5074); "
          ~ "use a private PRNG if you need a fixed stream";
        srand($seed);
    }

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
