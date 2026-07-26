// QYENOS — Cloud Functions: Auxiliary Auth Callables
// Loops 046, 048, 052, 053, 054.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

/// Loop 046: Sync Firestore when user updates phone number
export const syncPhoneNumberChange = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Must be authenticated.");
  }
  const uid = request.auth.uid;
  const newPhone = request.data?.phoneNumber;
  if (!newPhone || typeof newPhone !== "string") {
    throw new HttpsError("invalid-argument", "Valid phone number required.");
  }

  const db = admin.firestore();
  const maskedPhone = newPhone.replace(/(\+\d{3})\d+(\d{4})/, "$1•••••$2");

  await db.collection("users").doc(uid).update({
    phoneNumber: maskedPhone,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  await db.collection("usersPrivate").doc(uid).set(
    {
      fullPhoneNumber: newPhone,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true }
  );

  return { success: true };
});

/// Loop 048: Validate referral code
export const validateReferralCode = onCall(async (request) => {
  const code = request.data?.code;
  if (!code || typeof code !== "string") {
    return { valid: false, message: "Referral code required." };
  }
  const db = admin.firestore();
  const codeSnap = await db.collection("referralCodes").doc(code.toUpperCase()).get();

  if (!codeSnap.exists) {
    return { valid: false, message: "Invalid referral code." };
  }
  const referrerUid = codeSnap.data()?.uid;
  if (request.auth && request.auth.uid === referrerUid) {
    return { valid: false, message: "Cannot use your own referral code." };
  }

  return { valid: true, referrerUid };
});

/// Loop 052: Rate limit OTP requests
export const checkOtpRateLimit = onCall(async (request) => {
  const key = request.data?.key;
  if (!key || typeof key !== "string") {
    throw new HttpsError("invalid-argument", "Rate limit key required.");
  }

  const db = admin.firestore();
  const now = Date.now();
  const windowMs = 60 * 60 * 1000;
  const limit = 5;

  const limitRef = db.collection("rateLimits").doc(key);
  const doc = await limitRef.get();

  if (!doc.exists) {
    await limitRef.set({ count: 1, windowStart: now });
    return { allowed: true };
  }

  const limitData = doc.data()!;
  if (now - limitData.windowStart > windowMs) {
    await limitRef.set({ count: 1, windowStart: now });
    return { allowed: true };
  }

  if (limitData.count >= limit) {
    return { allowed: false, retryAfterSeconds: Math.ceil((windowMs - (now - limitData.windowStart)) / 1000) };
  }

  await limitRef.update({ count: admin.firestore.FieldValue.increment(1) });
  return { allowed: true };
});

/// Loop 053: Revoke device session
export const revokeDeviceSession = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Must be authenticated.");
  }
  const uid = request.auth.uid;
  const deviceId = request.data?.deviceId;
  if (!deviceId) {
    throw new HttpsError("invalid-argument", "Device ID required.");
  }

  const db = admin.firestore();
  await db.collection("userTokens").doc(uid).collection("devices").doc(deviceId).update({
    revoked: true,
    revokedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { success: true };
});

/// Loop 054: Submit account recovery request
export const submitAccountRecoveryRequest = onCall(async (request) => {
  const { name, phone, details } = request.data || {};
  if (!details || typeof details !== "string") {
    throw new HttpsError("invalid-argument", "Details required.");
  }

  const db = admin.firestore();
  const ref = db.collection("accountRecoveryRequests").doc();
  await ref.set({
    id: ref.id,
    submittedName: name || "Anonymous",
    oldPhoneNumber: phone || null,
    details: details,
    status: "pending",
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { success: true, requestId: ref.id };
});
