// QYENOS — Cloud Function: closeDemand
// Loop 208: Early buyer-initiated demand closure.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const closeDemand = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated.",
    );
  }

  const { demandId } = request.data || {};
  const docRef = db.collection("buyerDemands").doc(demandId);
  const doc = await docRef.get();

  if (!doc.exists) {
    throw new HttpsError("not-found", "Demand not found.");
  }

  if (doc.data()?.buyerUid !== request.auth.uid) {
    throw new HttpsError(
      "permission-denied",
      "Only the owning buyer can close this demand.",
    );
  }

  const now = new Date().toISOString();
  await docRef.update({
    status: "closed",
    updatedAt: now,
  });

  return { success: true, demandId, status: "closed" };
});
