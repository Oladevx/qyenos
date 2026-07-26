# ADR 0004: 3-Tier Firebase Flavor Isolation

## Context
Experimental features or staging tests must never touch production Firestore data or consume production quotas.

## Decision
We established 3 separate Firebase projects: `qyenos-dev`, `qyenos-staging`, and `qyenos-prod`.

## Consequences
- **Pros**: Complete security, billing, and data isolation between environments.
- **Cons**: Managing 3 sets of option configuration files (`firebase_options_*.dart`).
