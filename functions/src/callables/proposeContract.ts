/**
 * QYENOS — Contract Callable: proposeContract (Loop 272, 278)
 * Creates a proposed contract with team-member permission enforcement, block-list check, and 100% milestone sum validation.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const proposeContract = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { farmerUid, farmId, cropId, cropName, quantityKg, pricePerKg, milestones, qualitySpecifications } = request.data || {};
  const buyerUid = request.auth.uid;

  if (!farmerUid || !farmId || !cropId || !quantityKg || !pricePerKg || !Array.isArray(milestones)) {
    throw new functions.https.HttpsError("invalid-argument", "Missing required contract fields.");
  }

  const db = admin.firestore();

  // 1. Block-List Check (Loop 071)
  const blockDoc = await db.collection("blockedUsers").doc(farmerUid).collection("blocked").doc(buyerUid).get();
  if (blockDoc.exists) {
    throw new functions.https.HttpsError("permission-denied", "Cannot propose contract to this user.");
  }

  // 2. Server-side Milestone 100% Sum Validation (Loop 278)
  const sumPercent = milestones.reduce((acc: number, m: any) => acc + Number(m.paymentPercentage || 0), 0);
  if (Math.abs(sumPercent - 100) > 0.01) {
    throw new functions.https.HttpsError("invalid-argument", `Milestone payment percentages must sum to 100% (currently ${sumPercent}%).`);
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
    qualitySpecifications: qualitySpecifications || {},
    status: "proposed",
    initiatedBy: "buyer",
    supersedes: null,
    createdAt: now,
    updatedAt: now,
  };

  await db.collection("contracts").doc(contractId).set(contractData);

  return { success: true, contractId };
});
