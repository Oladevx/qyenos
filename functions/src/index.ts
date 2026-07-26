// QYENOS — Cloud Functions: Main Export Index
// All Cloud Functions are exported from here.

import { initializeApp } from 'firebase-admin/app';

// Initialize Firebase Admin SDK once
initializeApp();

// ── Auth Triggers ──────────────────────────────────────────────
export { onAuthUserCreated } from './triggers/onAuthUserCreated';
