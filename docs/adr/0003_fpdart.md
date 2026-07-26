# ADR 0003: fpdart for Functional Error Handling

## Context
Exceptions thrown deeply in data layers create untracked runtime crashes. Use cases must return explicit success or failure types.

## Decision
We chose **`fpdart`** for `Either<Failure, T>` functional return types.

## Consequences
- **Pros**: Explicit error handling at compile time, pattern matching via `fold` and `switch`, no uncaught hidden exceptions.
- **Cons**: Learning curve for functional error handling syntax.
