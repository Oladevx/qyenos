# ADR 0001: Riverpod for State Management

## Context
QYENOS requires a robust, compile-safe state management solution capable of handling offline caching, dependency injection, and clean architecture across 540+ loops.

## Decision
We chose **Riverpod 2.x** (`flutter_riverpod` + `riverpod_generator`) with `@riverpod` annotations.

## Consequences
- **Pros**: Compile-time safety, easy scoping, global provider overrides for unit/widget testing without BuildContext.
- **Cons**: Requires running `build_runner` for code generation during development.
