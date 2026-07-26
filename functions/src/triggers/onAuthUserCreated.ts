// QYENOS — Cloud Functions: Auth Trigger
// Loop 032: Triggered automatically on Firebase Auth user creation.
// Idempotently creates users/{uid} base doc and initializes custom claim role: null.

import * as functions from 'firebase-functions/v1';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';
import { getAuth } from 'firebase-admin/auth';

export const onAuthUserCreated = functions.auth.user().onCreate(async (user) => {
  const db = getFirestore();
  const auth = getAuth();
  const userRef = db.collection('users').doc(user.uid);

  try {
    // 1. Idempotency check — check if doc already exists
    const docSnap = await userRef.get();
    if (docSnap.exists) {
      console.log(`ℹ️ Document users/${user.uid} already exists. Skipping creation.`);
      return;
    }

    // 2. Create canonical users/{uid} document with base schema
    await userRef.set({
      uid: user.uid,
      phoneNumber: user.phoneNumber || null,
      email: user.email || null,
      role: null,
      onboardingComplete: false,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });

    // 3. Set initial custom claim role: null
    await auth.setCustomUserClaims(user.uid, { role: null });

    console.log(`✅ Initialized user record and role: null claim for ${user.uid}`);
  } catch (error) {
    console.error(`❌ Error in onAuthUserCreated for ${user.uid}:`, error);
    throw error;
  }
});
