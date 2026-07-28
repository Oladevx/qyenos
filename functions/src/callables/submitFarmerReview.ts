/**
 * QYENOS — Marketplace Callable: submitFarmerReview (Loops 268 & 269)
 * Submits a rating/review for a farmer, verifying transaction reference legitimacy before saving.
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

export const submitFarmerReview = functions.https.onCall(async (request) => {
  if (!request.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Auth required.");
  }

  const { farmerUid, rating, comment, transactionReference } = request.data || {};

  if (!farmerUid || !rating || rating < 1 || rating > 5) {
    throw new functions.https.HttpsError("invalid-argument", "farmerUid and rating (1–5) are required.");
  }

  const db = admin.firestore();
  const buyerUid = request.auth.uid;

  // 1. Transaction Reference Legitimacy Check (Loop 268)
  let isVerifiedTransaction = false;
  if (transactionReference) {
    const resDoc = await db.collection("demandReservations").doc(transactionReference).get();
    if (resDoc.exists) {
      const resData = resDoc.data()!;
      if (resData.buyerUid === buyerUid && resData.farmerUid === farmerUid) {
        isVerifiedTransaction = true;
      }
    }
  }

  // 2. Fetch Buyer Profile Name
  const buyerDoc = await db.collection("users").doc(buyerUid).get();
  const buyerName = buyerDoc.exists ? buyerDoc.data()?.displayName || "Verified Buyer" : "Verified Buyer";

  const reviewId = `rev_${Date.now()}`;
  const reviewData = {
    reviewId,
    farmerUid,
    buyerUid,
    buyerName,
    rating,
    comment: comment || "",
    transactionReference: transactionReference || null,
    isVerifiedTransaction,
    createdAt: new Date().toISOString(),
  };

  // Save to farmerReviews/{farmerUid}/reviews/{reviewId}
  await db
    .collection("farmerReviews")
    .doc(farmerUid)
    .collection("reviews")
    .doc(reviewId)
    .set(reviewData);

  // 3. Recompute Farmer Reputation Score
  const reviewsSnap = await db
    .collection("farmerReviews")
    .doc(farmerUid)
    .collection("reviews")
    .get();

  if (!reviewsSnap.empty) {
    const ratings = reviewsSnap.docs.map((doc) => doc.data().rating);
    const avgRating = Math.round((ratings.reduce((a, b) => a + b, 0) / ratings.length) * 10) / 10;
    await db.collection("farmerReviews").doc(farmerUid).set(
      {
        averageRating: avgRating,
        totalReviews: reviewsSnap.size,
        updatedAt: new Date().toISOString(),
      },
      { merge: true }
    );
  }

  return {
    success: true,
    reviewId,
    isVerifiedTransaction,
  };
});
