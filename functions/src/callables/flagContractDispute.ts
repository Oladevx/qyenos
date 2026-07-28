/**
 * QYENOS — Contract Callable: flagContractDispute (Loop 283)
 * Flags a contract dispute for admin review and updates contract status to 'disputed'.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const flagContractDispute = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { contractId, reason, details } = request.data || {};
  if (!contractId || !reason) {
    throw new functions.https.HttpsError("invalid-argument", "contractId and reason required.");
  }

  const db = admin.firestore();
  const disputeId = `disp_${Date.now()}`;
  const now = new Date().toISOString();

  await db.collection("contractDisputes").doc(disputeId).set({
    disputeId,
    contractId,
    raisedByUid: request.auth.uid,
    reason,
    details: details || "",
    status: "open",
    createdAt: now,
  });

  await db.collection("contracts").doc(contractId).update({
    status: "disputed",
    updatedAt: now,
  });

  return { success: true, disputeId, contractId };
});
