// QYENOS — Cloud Functions: deleteAccount Callable
// Loop 040: Data deletion & anonymization handler with DATA_DELETION_HANDLERS registry.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

type DeletionHandler = (uid: string, db: admin.firestore.Firestore) => Promise<void>;

const DATA_DELETION_HANDLERS: DeletionHandler[] = [
  async (uid, db) => {
    await db.collection("users").doc(uid).delete();
    await db.collection("usersPrivate").doc(uid).delete();
  },
  async (uid, db) => {
    const tokensSnap = await db.collection("userTokens").doc(uid).collection("devices").get();
    const batch = db.batch();
    tokensSnap.docs.forEach((doc) => batch.delete(doc.ref));
    batch.delete(db.collection("userTokens").doc(uid));
    await batch.commit();
  },
  async (uid, db) => {
    const contractsSnap = await db
      .collection("contracts")
      .where("farmerUid", "==", uid)
      .get();
    const batch = db.batch();
    contractsSnap.docs.forEach((doc) => {
      batch.update(doc.ref, {
        farmerUid: "[deleted_user]",
        farmerName: "Deleted User",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    });
    await batch.commit();
  },
];

export const deleteAccount = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "Must be authenticated to delete account."
    );
  }

  const uid = request.auth.uid;
  const db = admin.firestore();

  const errors: Error[] = [];
  for (const handler of DATA_DELETION_HANDLERS) {
    try {
      await handler(uid, db);
    } catch (err) {
      errors.push(err as Error);
    }
  }

  if (errors.length > 0) {
    console.error(`Partial failure during account deletion for ${uid}:`, errors);
    throw new HttpsError(
      "internal",
      `Account deletion partially failed. ${errors.length} handler(s) reported errors.`
    );
  }

  try {
    await admin.auth().deleteUser(uid);
  } catch (err) {
    console.error(`Failed to delete auth user record for ${uid}:`, err);
  }

  return { success: true };
});
