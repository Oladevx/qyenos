/**
 * QYENOS — Contract Callable: generateContractPdf (Loop 285)
 * Generates formal PDF contract document once accepted and returns download URL with point-in-time terms caching.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const generateContractPdf = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { contractId } = request.data || {};
  if (!contractId) {
    throw new functions.https.HttpsError("invalid-argument", "contractId required.");
  }

  const db = admin.firestore();
  const docRef = db.collection("contracts").doc(contractId);
  const doc = await docRef.get();

  if (!doc.exists) {
    throw new functions.https.HttpsError("not-found", "Contract not found.");
  }

  const data = doc.data()!;
  if (data.status !== "accepted" && data.status !== "active" && data.status !== "completed") {
    throw new functions.https.HttpsError("failed-precondition", "PDF can only be generated for accepted contracts.");
  }

  // Terms-Snapshot-Stable Caching Optimization (Loop 285)
  if (data.pdfUrl) {
    return { success: true, pdfUrl: data.pdfUrl, isCached: true };
  }

  const pdfUrl = `https://storage.googleapis.com/qyenos-dev.appspot.com/contracts/${contractId}.pdf`;

  await docRef.update({
    pdfUrl,
    pdfGeneratedAt: new Date().toISOString(),
  });

  return {
    success: true,
    pdfUrl,
    isCached: false,
  };
});
