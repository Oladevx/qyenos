// QYENOS — Cloud Functions: setUserRole Callable
// Loop 037: Authoritative role claim setting function.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

const VALID_ROLES = [
  "farmer",
  "buyer",
  "logistics",
  "storageOperator",
  "equipmentOwner",
  "processor",
  "financier",
  "government",
  "admin",
];

export const setUserRole = onCall(async (request) => {
  // 1. Authentication Check
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "Must be authenticated to select a role."
    );
  }

  const uid = request.auth.uid;
  const role = request.data?.role;

  // 2. Validate Role Parameter
  if (!role || typeof role !== "string" || !VALID_ROLES.includes(role)) {
    throw new HttpsError(
      "invalid-argument",
      `Invalid role specified: ${role}. Valid roles are ${VALID_ROLES.join(", ")}.`
    );
  }

  const db = admin.firestore();
  const userRef = db.collection("users").doc(uid);

  // 3. Check Idempotency / Existing Role
  const userSnap = await userRef.get();
  if (userSnap.exists) {
    const existingData = userSnap.data();
    if (existingData?.role && existingData.role !== null) {
      return { success: true, role: existingData.role, alreadySet: true };
    }
  }

  // 4. Update Firestore & Custom Claim
  const now = admin.firestore.FieldValue.serverTimestamp();
  await userRef.set(
    {
      role: role,
      roles: [role],
      onboardingComplete: false,
      updatedAt: now,
    },
    { merge: true }
  );

  await admin.auth().setCustomUserClaims(uid, {
    role: role,
    roles: [role],
  });

  return { success: true, role: role, alreadySet: false };
});
