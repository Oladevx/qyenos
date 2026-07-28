/**
 * QYENOS — Contract Callable: applyForContract (Loop 276)
 * Farmer-initiated contract application callable with initiatedBy: 'farmer'.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const applyForContract = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { buyerUid, farmId, cropId, cropName, quantityKg, pricePerKg, milestones } = request.data || {};
  const farmerUid = request.auth.uid;

  if (!buyerUid || !farmId || !cropId || !quantityKg || !pricePerKg || !Array.isArray(milestones)) {
    throw new functions.https.HttpsError("invalid-argument", "Missing required contract fields.");
  }

  const db = admin.firestore();

  // Block-list check (Loop 071)
  const blockDoc = await db.collection("blockedUsers").doc(buyerUid).collection("blocked").doc(farmerUid).get();
  if (blockDoc.exists) {
    throw new functions.https.HttpsError("permission-denied", "Cannot apply for contract to this buyer.");
  }

  const contractId = `contract_${Date.now()}`;
  const now = new Date().toISOString();

  const contractData = {
    contractId,
    buyerUid,
    farmerUid,
    farmId,
    cropId,
    cropName: cropName || "Crop",
    quantityKg,
    pricePerKg,
    totalValue: quantityKg * pricePerKg,
    milestones: milestones.map((m: any, idx: number) => ({
      id: m.id || `m_${idx + 1}`,
      description: m.description,
      dueDate: m.dueDate,
      paymentPercentage: m.paymentPercentage,
      deliverableStatus: "pending",
      paymentStatus: "pending",
    })),
    status: "proposed",
    initiatedBy: "farmer",
    supersedes: null,
    createdAt: now,
    updatedAt: now,
  };

  await db.collection("contracts").doc(contractId).set(contractData);

  return { success: true, contractId };
});
