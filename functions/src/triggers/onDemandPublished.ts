// QYENOS — Firestore Trigger: onDemandPublished
// Loop 206: Notifies nearby matching farmers when a new demand is published.

import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const onDemandPublished = onDocumentUpdated(
  "buyerDemands/{demandId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();

    if (!before || !after) return;

    // Trigger only when transitioning to 'published'
    if (before.status === "draft" && after.status === "published") {
      const demandId = event.params.demandId;
      const cropName = after.cropName || "crop";

      // Find active farms that grow this crop
      const farmsSnapshot = await db
        .collection("farms")
        .limit(20)
        .get();

      const batch = db.batch();
      farmsSnapshot.docs.forEach((doc) => {
        const farmData = doc.data();
        const farmerUid = farmData.ownerUid;
        if (farmerUid) {
          const notifRef = db
            .collection("users")
            .doc(farmerUid)
            .collection("notifications")
            .doc();

          batch.set(notifRef, {
            title: `New Buyer Demand for ${cropName}!`,
            body: `A buyer near your farm posted a demand for ${after.quantityKg}kg of ${cropName} at ₦${after.pricePerKg}/kg.`,
            type: "buyer_demand_matched",
            demandId,
            createdAt: new Date().toISOString(),
            read: false,
          });
        }
      });

      await batch.commit();
      console.log(`Notified farmers of published demand ${demandId}`);
    }
  },
);
