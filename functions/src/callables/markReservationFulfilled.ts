// QYENOS — Cloud Function: markReservationFulfilled
// Loop 218 & 221: Marks reservation as fulfilled and triggers reliability score recalculation.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const markReservationFulfilled = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated.",
    );
  }

  const { reservationId } = request.data || {};
  const resRef = db.collection("demandReservations").doc(reservationId);
  const resDoc = await resRef.get();

  if (!resDoc.exists) {
    throw new HttpsError(
      "not-found",
      "Reservation not found.",
    );
  }

  const resData = resDoc.data()!;
  const uid = request.auth.uid;
  if (resData.farmerUid !== uid && resData.buyerUid !== uid) {
    throw new HttpsError(
      "permission-denied",
      "Only reservation participants can mark it as fulfilled.",
    );
  }

  const now = new Date().toISOString();
  await resRef.update({
    status: "fulfilled",
    fulfilledAt: now,
    updatedAt: now,
  });

  // Record purchase history for buyer (Loop 112)
  const buyerUid = resData.buyerUid;
  const purchaseRef = db
    .collection("buyerPurchaseHistory")
    .doc(buyerUid)
    .collection("purchases")
    .doc();

  await purchaseRef.set({
    reservationId,
    demandId: resData.demandId,
    farmerUid: resData.farmerUid,
    quantityKg: resData.quantityKg,
    cropName: resData.cropName || "Crop",
    pricePerKg: resData.pricePerKg || 0,
    fulfilledAt: now,
  });

  // Recalculate Buyer Reliability Score (Loop 221)
  const purchasesSnapshot = await db
    .collection("buyerPurchaseHistory")
    .doc(buyerUid)
    .collection("purchases")
    .get();

  const count = purchasesSnapshot.size;
  // Score formula: baseline 80 + 2 per completed transaction, max 100
  const newScore = Math.min(100, 80 + count * 2);

  await db.collection("users").doc(buyerUid).set(
    {
      reliabilityScore: newScore,
      completedTransactions: count,
      updatedAt: now,
    },
    { merge: true },
  );

  return { success: true, reservationId, newScore };
});
