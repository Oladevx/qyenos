// QYENOS — Scheduled Function: expireStaleDemands
// Loop 224: Daily scheduled job transitioning past-harvest demands to expired or fulfilled.

import { onSchedule } from "firebase-functions/v2/scheduler";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const expireStaleDemands = onSchedule({
  schedule: "every 24 hours",
}, async () => {
  const now = new Date();
  const snapshot = await db
    .collection("buyerDemands")
    .where("status", "==", "published")
    .get();

  let expiredCount = 0;
  const batch = db.batch();

  snapshot.docs.forEach((doc) => {
    const data = doc.data();
    const harvestEnd = new Date(data.harvestWindowEnd);

    if (harvestEnd < now) {
      const reservedKg = data.reservedQuantityKg || 0;
      const totalKg = data.quantityKg || 0;
      const newStatus = reservedKg >= totalKg ? "fulfilled" : "expired";

      batch.update(doc.ref, {
        status: newStatus,
        updatedAt: now.toISOString(),
      });

      expiredCount++;
    }
  });

  if (expiredCount > 0) {
    await batch.commit();
    console.log(`Expired/fulfilled ${expiredCount} stale buyer demands.`);
  }
});
