// QYENOS — Cloud Functions: Main Export Index
// All Cloud Functions are exported from here.
// Each function is defined in its own file and imported here.

import { initializeApp } from 'firebase-admin/app';

// Initialize Firebase Admin SDK once
initializeApp();

// ── Callable Functions ────────────────────────────────────────
// Exported as they are created per loop:

// Loop 026 — Auth
// export { setUserRole } from './callable/set_user_role';

// Loop 059 — Crop Recommendation Agent
// export { invokeAgent } from './callable/invoke_agent';

// Loop 049 — Weather
// export { fetchWeatherForFarm } from './callable/fetch_weather';

// ── Firestore Triggers ─────────────────────────────────────────
// Loop 026 — Auth
// export { onUserCreate, onUserDelete } from './triggers/auth/on_user_create';

// ── Scheduled Functions ────────────────────────────────────────
// Loop 049 — Weather (every 6h)
// export { scheduledWeatherFetch } from './scheduled/weather_fetch';

// Loop 000 — System Health (every 5min)
// export { writeSystemHealth } from './scheduled/system_health';

// ── Placeholder export to prevent TypeScript error on empty index ──
export const _placeholder = 'QYENOS Functions — Phase 0 Scaffold';
