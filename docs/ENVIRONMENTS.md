# QYENOS — Environments & Build Flavor Guide

## 1. Firebase Environments

QYENOS runs 3 isolated Firebase backend environments:

| Environment | Firebase Project ID | Suffix / Flavor | Purpose |
|---|---|---|---|
| **Dev** | `qyenos-dev` | `dev` | Active developer feature testing |
| **Staging** | `qyenos-staging` | `staging` | Integration testing, PR preview, QA |
| **Production** | `qyenos-prod` | `prod` | Live production user data |

---

## 2. Running Flavors Locally

To run the app locally targeting a specific environment:

```bash
cd apps/mobile

# Dev Flavor (default)
flutter run --flavor dev -t lib/main_dev.dart

# Staging Flavor
flutter run --flavor staging -t lib/main_staging.dart

# Production Flavor
flutter run --flavor prod -t lib/main_prod.dart
```

---

## 3. Secret Management & Secrets

- **Client App**: No private API keys or secrets are stored in the Flutter codebase. All API keys are loaded at runtime from Google Secret Manager.
- **Cloud Functions**: Bound via `defineSecret` in TypeScript Functions (2nd Gen).

---

## 4. CI/CD Pipeline & Deployment

- **PR Checks (`.github/workflows/pr-checks.yml`)**: Triggered on every Pull Request. Runs format, linter, `build_runner`, and test suites.
- **Deploy Functions (`.github/workflows/deploy-functions.yml`)**:
  - Push to `dev` branch ➔ Deploys to `qyenos-dev`
  - Push to `develop` branch ➔ Deploys to `qyenos-staging`
  - Push to `main` branch ➔ Deploys to `qyenos-prod`

---

## 5. First-Day Developer Setup Checklist

1. Clone repository: `git clone https://github.com/pastrola1-cmd/qyenos.git`
2. Install Flutter SDK (`>=3.24.0`) and Node.js (`>=20.0.0`)
3. Install dependencies:
   - `cd apps/mobile && flutter pub get`
   - `cd functions && npm install`
4. Run app: `flutter run --flavor dev -t lib/main_dev.dart`
