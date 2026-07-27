// QYENOS — Cloud Function: publishDemand
// Loop 197: Transitions demand from draft to published.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const publishDemand = onCall(async (request) => {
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
      "Only the owning buyer can publish this demand.",
    );
  }

  const now = new Date().toISOString();
  await docRef.update({
    status: "published",
    updatedAt: now,
  });

  return { success: true, demandId, status: "published" };
});
