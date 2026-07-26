# QYENOS 🌾
### The Intelligence Layer of African Agriculture

> An AI-powered agricultural intelligence platform connecting farmers, buyers, logistics providers, cooperatives, and government stakeholders across Africa.

---

## Monorepo Structure

```
qyenos/
├── apps/
│   ├── mobile/          # Flutter app (Android / iOS / Web)
│   └── web/             # Next.js web portal (Government/Research Dashboard — Phase 4)
├── functions/           # Firebase Cloud Functions (TypeScript)
├── cloud_run/           # Cloud Run microservices (heavy/long-running jobs)
├── firebase/            # Firestore rules, indexes, storage rules, Remote Config
├── docs/                # Engineering blueprint, loop index, ADRs
└── .github/
    └── workflows/       # CI/CD pipelines
```

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter (Riverpod + GoRouter + Freezed) |
| Web Portal | Next.js (Phase 4) |
| Primary DB | Firestore |
| Auth | Firebase Auth (Phone OTP + Google) |
| Storage | Firebase Cloud Storage |
| Push Notifications | Firebase Cloud Messaging |
| Backend Functions | Cloud Functions v2 (Node.js / TypeScript) |
| Heavy Jobs | Cloud Run (TypeScript / Python containers) |
| AI / ML | Vertex AI (Gemini) — 10 specialized agents |
| Local Cache | Isar (feature data) + Hive (prefs) |
| Geo-indexing | geoflutterfire2 (geohash) |
| CI/CD | GitHub Actions + Codemagic/Fastlane |

## Environments

| Environment | Firebase Project | Flutter Flavor |
|---|---|---|
| Development | `qyenos-dev` | `dev` |
| Staging | `qyenos-staging` | `staging` |
| Production | `qyenos-prod` | `prod` |

## Getting Started

### Prerequisites
- Flutter SDK >= 3.24.0
- Node.js >= 20.x
- Firebase CLI >= 13.x
- FlutterFire CLI
- Melos (monorepo tooling)

### Setup
```bash
# Install melos
dart pub global activate melos

# Bootstrap the monorepo
melos bootstrap

# Run the dev app
cd apps/mobile
flutter run --flavor dev -t lib/main_dev.dart

# Run Cloud Functions locally
cd functions
npm install
npm run serve
```

## Architecture
This project follows **Clean Architecture** with a **feature-first folder structure**.
See `docs/ARCHITECTURE.md` for the full engineering blueprint.

## Roadmap Phases
- **Phase 0 (Foundation):** Scaffold, CI/CD, architecture base, design system
- **Phase 1 (MVP):** Auth, Onboarding, Weather, Crop Recommendation, Planting Calendar, Basic Matching
- **Phase 2 (V2):** Marketplace, Contracts, Disease Detection, AI Advisor Chat
- **Phase 3 (V3):** Equipment, Cold Storage, Logistics, Processing Network
- **Phase 4 (Enterprise):** Export Hub, Finance, Warehouse Receipts, Traceability, Cooperatives, Government/Research Dashboards
- **Phase 5 (Africa Expansion):** Multi-country, multi-currency
- **Phase 6 (Global):** Cross-border trading, carbon credits, enterprise APIs

---
*Built with ❤️ for African farmers*
