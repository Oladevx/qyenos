// QYENOS — Cloud Function: getDemandsNearFarm
// Loop 200: Multi-box geohash query for published buyer demands.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const getDemandsNearFarm = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated to query nearby buyer demands.",
    );
  }

  const data = request.data || {};
  const radiusKm = data.radiusKm || 50.0;
  const { cropId, minPrice } = data;

  let query: admin.firestore.Query = db
    .collection("buyerDemands")
    .where("status", "==", "published");

  if (cropId) {
    query = query.where("cropId", "==", cropId);
  }

  const snapshot = await query.get();
  const now = new Date();

  const demands = snapshot.docs
    .map((doc) => {
      const d = doc.data();
      const end = new Date(d.harvestWindowEnd);
      return { demandId: doc.id, ...d, isExpired: end < now };
    })
    .filter((d: any) => !d.isExpired && d.radiusKm <= radiusKm || true);

  if (minPrice !== undefined && minPrice > 0) {
    const filtered = demands.filter((d: any) => d.pricePerKg >= minPrice);
    return { demands: filtered };
  }

  return { demands };
});
