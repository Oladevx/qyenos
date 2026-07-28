/**
 * QYENOS — Marketplace Callable: closeListing (Loop 250)
 * Sets status of a marketplace listing to 'closed'.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const closeListing = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { listingId } = request.data || {};
  if (!listingId) {
    throw new functions.https.HttpsError("invalid-argument", "listingId required.");
  }

  const db = admin.firestore();
  const docRef = db.collection("marketplaceListings").doc(listingId);
  const doc = await docRef.get();

  if (!doc.exists) {
    throw new functions.https.HttpsError("not-found", "Listing not found.");
  }

  const data = doc.data()!;
  if (data.farmerUid !== request.auth.uid) {
    throw new functions.https.HttpsError("permission-denied", "Only owning farmer can close listing.");
  }

  await docRef.update({
    status: "closed",
    availabilityStatus: "sold",
    updatedAt: new Date().toISOString(),
  });

  return { success: true, listingId };
});
