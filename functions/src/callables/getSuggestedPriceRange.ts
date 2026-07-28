/**
 * QYENOS — Marketplace Callable: getSuggestedPriceRange (Loop 265)
 * Returns suggested reference asking price range for a crop based on reference pricing and recent published listings.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

const STATIC_PRICES: Record<string, number> = {
  maize: 180,
  rice: 380,
  cassava: 85,
  yam: 250,
  sorghum: 160,
  groundnut: 450,
  cowpea: 520,
  tomato: 220,
};

export const getSuggestedPriceRange = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { cropId } = request.data || {};
  if (!cropId) {
    throw new functions.https.HttpsError("invalid-argument", "cropId required.");
  }

  const db = admin.firestore();

  try {
    const snap = await db
      .collection("marketplaceListings")
      .where("cropId", "==", cropId)
      .where("status", "==", "published")
      .limit(10)
      .get();

    let avgPrice = STATIC_PRICES[cropId.toLowerCase()] || 200;

    if (!snap.empty) {
      const prices = snap.docs.map((doc) => doc.data().askingPricePerKg).filter((p) => typeof p === "number" && p > 0);
      if (prices.length > 0) {
        avgPrice = prices.reduce((a, b) => a + b, 0) / prices.length;
      }
    }

    const minPrice = Math.round(avgPrice * 0.85);
    const maxPrice = Math.round(avgPrice * 1.15);

    return {
      cropId,
      avgPrice: Math.round(avgPrice),
      minPrice,
      maxPrice,
      hasSufficientData: !snap.empty,
      message: snap.empty
        ? "No recent local listings found — showing platform reference estimate."
        : `Based on ${snap.size} recent published listing(s).`,
    };
  } catch (err: any) {
    throw new functions.https.HttpsError("internal", err.message || "Failed to fetch price suggestion.");
  }
});
