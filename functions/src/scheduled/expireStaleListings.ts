/**
 * QYENOS — Marketplace Scheduled Job: expireStaleListings (Loop 258)
 * Runs daily at midnight to auto-archive listings whose harvest date has passed grace period (+14 days).
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const expireStaleListings = functions.pubsub
  .schedule("every 24 hours")
  .onRun(async () => {
    const db = admin.firestore();
    const now = new Date();
    const GRACE_PERIOD_DAYS = 14;

    const snap = await db
      .collection("marketplaceListings")
      .where("status", "==", "published")
      .get();

    if (snap.empty) return null;

    const batch = db.batch();
    let expiredCount = 0;

    snap.docs.forEach((doc) => {
      const data = doc.data();
      const harvestDate = new Date(data.harvestDate);
      const cutoffDate = new Date(harvestDate.getTime() + GRACE_PERIOD_DAYS * 24 * 60 * 60 * 1000);

      if (cutoffDate < now) {
        batch.update(doc.ref, {
          status: "expired",
          availabilityStatus: "expired",
          updatedAt: now.toISOString(),
        });
        expiredCount++;
      }
    });

    if (expiredCount > 0) {
      await batch.commit();
      console.log(`[expireStaleListings] Expired ${expiredCount} stale marketplace listings.`);
    }

    return null;
  });
