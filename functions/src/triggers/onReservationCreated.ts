// QYENOS — Firestore Trigger: onReservationCreated
// Loop 207: Notifies buyer and team members when a farmer reserves supply.

import { onDocumentCreated } from "firebase-functions/v2/firestore";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const onReservationCreated = onDocumentCreated(
  "demandReservations/{reservationId}",
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    const buyerUid = data.buyerUid;
    const cropName = data.cropName || "produce";
    const quantityKg = data.quantityKg;
    const reservationId = event.params.reservationId;

    if (buyerUid) {
      const notifRef = db
        .collection("users")
        .doc(buyerUid)
        .collection("notifications")
        .doc();

      await notifRef.set({
        title: "Supply Reserved for Your Demand!",
        body: `A farmer committed ${quantityKg}kg of ${cropName} against your active demand.`,
        type: "demand_reservation_created",
        reservationId,
        demandId: data.demandId,
        createdAt: new Date().toISOString(),
        read: false,
      });

      console.log(`Notified buyer ${buyerUid} of reservation ${reservationId}`);
    }
  },
);
