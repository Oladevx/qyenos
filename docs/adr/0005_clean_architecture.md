# ADR 0005: Strict Clean Architecture

## Context
A codebase supporting 540 loops across mobile and web requires strict separation of concerns to maintain testability and prevent UI coupling to Firebase.

## Decision
We enforce strict 3-layer Clean Architecture:
1. **Domain**: Entities, Repositories (abstract contracts), UseCases (pure Dart, zero Flutter/Firebase imports).
2. **Data**: Models, DataSources, RepositoryImpls (Firebase/Hive implementations).
3. **Presentation**: Screens, Widgets, Riverpod State Providers.

## Consequences
- **Pros**: 100% testable domain logic, easy database replacement, UI never touches Firebase directly.
- **Cons**: More boilerplate files per feature directory.
