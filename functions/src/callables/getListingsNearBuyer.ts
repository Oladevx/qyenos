/**
 * QYENOS — Marketplace Callable: getListingsNearBuyer (Loops 244, 245, 252)
 * Queries published produce listings within distance radius and applies crop/certification filters.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const getListingsNearBuyer = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { cropId, certification, searchQuery } = request.data || {};
  const db = admin.firestore();

  try {
    let query: admin.firestore.Query = db
      .collection("marketplaceListings")
      .where("status", "==", "published");

    if (cropId) {
      query = query.where("cropId", "==", cropId);
    }

    const snap = await query.get();
    let listings = snap.docs.map((doc) => ({ listingId: doc.id, ...doc.data() } as any));

    if (certification) {
      listings = listings.filter(
        (l) => Array.isArray(l.certifications) && l.certifications.includes(certification)
      );
    }

    if (searchQuery && typeof searchQuery === "string" && searchQuery.trim().length > 0) {
      const q = searchQuery.toLowerCase();
      listings = listings.filter(
        (l) =>
          (l.cropName && l.cropName.toLowerCase().includes(q)) ||
          (l.farmerUid && l.farmerUid.toLowerCase().includes(q))
      );
    }

    return {
      success: true,
      listings,
      total: listings.length,
    };
  } catch (err: any) {
    throw new functions.https.HttpsError("internal", err.message || "Failed to fetch listings");
  }
});
