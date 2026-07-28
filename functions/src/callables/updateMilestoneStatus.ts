/**
 * QYENOS — Contract Callable: updateMilestoneStatus (Loop 280)
 * Updates deliverable/payment status per milestone and auto-completes contract when all milestones are done.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const updateMilestoneStatus = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { contractId, milestoneId, field, value } = request.data || {};
  if (!contractId || !milestoneId || !field || !value) {
    throw new functions.https.HttpsError("invalid-argument", "Missing required parameters.");
  }

  const db = admin.firestore();
  const docRef = db.collection("contracts").doc(contractId);
  const doc = await docRef.get();

  if (!doc.exists) {
    throw new functions.https.HttpsError("not-found", "Contract not found.");
  }

  const data = doc.data()!;
  const milestones: any[] = data.milestones || [];
  const now = new Date().toISOString();

  const idx = milestones.findIndex((m) => m.id === milestoneId);
  if (idx === -1) {
    throw new functions.https.HttpsError("not-found", "Milestone not found.");
  }

  if (field === "deliverable") {
    milestones[idx].deliverableStatus = value;
    if (value === "completed") milestones[idx].completedAt = now;
  } else if (field === "payment") {
    milestones[idx].paymentStatus = value;
    if (value === "paid") milestones[idx].paidAt = now;
  }

  // Auto-completion trigger (Loop 280): Check if all milestones are complete & paid!
  const allComplete = milestones.every(
    (m) => m.deliverableStatus === "completed" && m.paymentStatus === "paid"
  );

  const updates: any = {
    milestones,
    updatedAt: now,
  };

  if (allComplete) {
    updates.status = "completed";
  }

  await docRef.update(updates);

  return { success: true, allComplete, contractId };
});
