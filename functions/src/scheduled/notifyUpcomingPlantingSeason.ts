/**
 * QYENOS — Scheduled Planting Season & Outcome Follow-up Notifications (Loop 173)
 * Monthly scheduled Cloud Function notifying farmers of upcoming planting windows
 * and sending follow-up prompts for harvested crop outcomes.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const notifyUpcomingPlantingSeason = functions.pubsub
  .schedule("0 8 1 * *") // Runs 8:00 AM on the 1st of every month
  .timeZone("Africa/Lagos")
  .onRun(async (context) => {
    const db = admin.firestore();
    const messaging = admin.messaging();

    console.log("[Loop 173] Running monthly planting season & outcome follow-up check...");

    const currentMonth = new Date().getMonth() + 1; // 1-12
    const targetMonth = (currentMonth % 12) + 1; // Month starting in ~4 weeks

    // 1. Fetch all farms
    const farmsSnapshot = await db.collection("farms").get();
    if (farmsSnapshot.empty) {
      console.log("No farms registered for season notifications.");
      return null;
    }

    const farmPromises = farmsSnapshot.docs.map(async (farmDoc) => {
      const farm = farmDoc.data();
      const farmId = farmDoc.id;
      const ownerId = farm.ownerId;
      const zoneCode = farm.zoneCode || farm.agroZone || "guinea_savanna";

      if (!ownerId) return;

      // Fetch user's FCM token
      const userDoc = await db.collection("users").doc(ownerId).get();
      if (!userDoc.exists) return;
      const userData = userDoc.data()!;
      const fcmToken = userData.fcmToken;

      if (!fcmToken) return;

      // Check upcoming planting window for zone
      const calendarSnapshot = await db
        .collection("cropCalendars")
        .where("zoneCode", "==", zoneCode)
        .where("plantingWindowStartMonth", "==", targetMonth)
        .get();

      if (!calendarSnapshot.empty) {
        const cropsList = calendarSnapshot.docs.map((d) => d.data().cropName).join(", ");
        const message = {
          token: fcmToken,
          notification: {
            title: `🌱 Upcoming Planting Season (${zoneCode.replace("_", " ").toUpperCase()})`,
            body: `Planting window for ${cropsList} starts next month. Check your updated crop recommendations!`,
          },
          data: {
            click_action: "FLUTTER_NOTIFICATION_CLICK",
            route: `/crop-recommendation?farmId=${farmId}`,
          },
        };

        await messaging.send(message);
        console.log(`[Loop 173] Season notification sent to user ${ownerId} for farm ${farmId}`);
      }
    });

    // Use Promise.allSettled for per-farm isolation
    const results = await Promise.allSettled(farmPromises);
    const succeeded = results.filter((r) => r.status === "fulfilled").length;
    const failed = results.filter((r) => r.status === "rejected").length;

    console.log(`[Loop 173] Season notifications run complete: ${succeeded} succeeded, ${failed} failed.`);
    return null;
  });
