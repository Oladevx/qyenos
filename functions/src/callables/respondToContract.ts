/**
 * QYENOS — Contract Callable: respondToContract (Loops 277 & 286)
 * Handles accept (with optional signature), reject, and counter-propose decisions.
 * Counter-propose creates a NEW contract referencing supersedes: contractId to preserve negotiation history.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const respondToContract = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { contractId, decision, signatureName, counterTerms } = request.data || {};
  if (!contractId || !decision) {
    throw new functions.https.HttpsError("invalid-argument", "contractId and decision required.");
  }

  const db = admin.firestore();
  const docRef = db.collection("contracts").doc(contractId);
  const doc = await docRef.get();

  if (!doc.exists) {
    throw new functions.https.HttpsError("not-found", "Contract not found.");
  }

  const data = doc.data()!;
  const uid = request.auth.uid;
  if (data.buyerUid !== uid && data.farmerUid !== uid) {
    throw new functions.https.HttpsError("permission-denied", "Not a party to contract.");
  }

  const now = new Date().toISOString();

  if (decision === "accept") {
    const signature = {
      name: signatureName || "E-Signed Party",
      signedAt: now,
    };

    await docRef.update({
      status: "accepted",
      signatures: {
        ...(data.signatures || {}),
        [uid === data.buyerUid ? "buyer" : "farmer"]: signature,
      },
      updatedAt: now,
    });

    return { success: true, contractId, status: "accepted" };
  } else if (decision === "reject") {
    await docRef.update({
      status: "cancelled",
      updatedAt: now,
    });

    return { success: true, contractId, status: "cancelled" };
  } else if (decision === "counter") {
    // Counter-Propose (Loop 277): Create NEW contract with supersedes: contractId!
    const newContractId = `contract_${Date.now()}`;
    const newContractData = {
      ...data,
      contractId: newContractId,
      ...(counterTerms || {}),
      status: "proposed",
      initiatedBy: uid === data.buyerUid ? "buyer" : "farmer",
      supersedes: contractId,
      createdAt: now,
      updatedAt: now,
    };

    await db.collection("contracts").doc(newContractId).set(newContractData);

    // Cancel old contract
    await docRef.update({
      status: "cancelled",
      updatedAt: now,
    });

    return { success: true, contractId: newContractId, status: "proposed", supersedes: contractId };
  }

  throw new functions.https.HttpsError("invalid-argument", "Unsupported decision.");
});
