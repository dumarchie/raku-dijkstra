## Raku idiom and simplicity

When implementing Raku code, prefer idiomatic Raku constructs over generic object-oriented or procedural programming patterns.

Before introducing a custom method, abstraction, helper class, role, or control-flow structure:

1. Check whether Raku already provides an idiomatic construct for the task.
2. Consider built-in roles, operators, metaoperators, junctions, sequences, multiple dispatch, and existing collection methods.
3. Prefer the simplest implementation that preserves the documented API and invariants.
4. Do not introduce abstractions merely for hypothetical extensibility or future reuse.
5. Do not replace concise, idiomatic Raku constructs with more explicit code unless there is a concrete technical justification.

When uncertain whether a construct is idiomatic Raku, investigate rather than defaulting to familiar patterns from other programming languages.

Explain non-obvious design choices and justify additional complexity.

## Initial implementation constraints

The graph representation does not need to be fully encapsulated initially. Prioritize implementation simplicity and development speed over strict encapsulation. This is an intentional trade-off, not a permanent API design requirement. We can revisit encapsulation when the initial implementation is complete.