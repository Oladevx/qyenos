// QYENOS — Cloud Function: reserveDemandSupply
// Loop 201: Atomic Firestore transaction to reserve supply against a buyer demand.
// Guarantees zero over-commitment under concurrent reservation attempts.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const reserveDemandSupply = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated to reserve demand supply.",
    );
  }

  const farmerUid = request.auth.uid;
  const data = request.data || {};
  const { demandId, farmId, quantityKg } = data;

  if (!demandId || !farmId || !quantityKg || quantityKg <= 0) {
    throw new HttpsError(
      "invalid-argument",
      "demandId, farmId, and positive quantityKg are required.",
    );
  }

  const demandRef = db.collection("buyerDemands").doc(demandId);
  const reservationsRef = db.collection("demandReservations");

  return db.runTransaction(async (transaction) => {
    const demandDoc = await transaction.get(demandRef);
    if (!demandDoc.exists) {
      throw new HttpsError(
        "not-found",
        "Target buyer demand does not exist.",
      );
    }

    const demandData = demandDoc.data()!;
    if (demandData.status !== "published") {
      throw new HttpsError(
        "failed-precondition",
        "Demand is not open for reservations.",
      );
    }

    const totalQuantityKg: number = demandData.quantityKg || 0;
    const currentReservedKg: number = demandData.reservedQuantityKg || 0;
    const remainingCapacity = totalQuantityKg - currentReservedKg;

    if (quantityKg > remainingCapacity) {
      throw new HttpsError(
        "resource-exhausted",
        `insufficient-capacity: requested ${quantityKg}kg exceeds remaining ${remainingCapacity}kg capacity.`,
      );
    }

    const newReservationRef = reservationsRef.doc();
    const now = new Date().toISOString();

    const reservationData = {
      demandId,
      farmId,
      farmerUid,
      buyerUid: demandData.buyerUid,
      quantityKg,
      cropName: demandData.cropName,
      pricePerKg: demandData.pricePerKg,
      status: "reserved",
      createdAt: now,
      updatedAt: now,
    };

    transaction.set(newReservationRef, reservationData);

    const updatedReservedKg = currentReservedKg + quantityKg;

    transaction.update(demandRef, {
      reservedQuantityKg: updatedReservedKg,
      updatedAt: now,
    });

    return {
      reservationId: newReservationRef.id,
      quantityKg,
      status: "reserved",
      remainingCapacity: totalQuantityKg - updatedReservedKg,
    };
  });
});
