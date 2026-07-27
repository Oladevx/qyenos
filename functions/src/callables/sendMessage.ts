// QYENOS — Cloud Function: sendMessage
// Loop 217: Send message callable with server-side block-list check (Loop 071 integration)
// and FCM push notification.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const sendMessage = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated.",
    );
  }

  const senderUid = request.auth.uid;
  const data = request.data || {};
  const { threadId, text, recipientUid, contextType, contextId } = data;

  if (!text || text.trim().length === 0) {
    throw new HttpsError(
      "invalid-argument",
      "Message text cannot be empty.",
    );
  }

  let threadRef = db.collection("messageThreads").doc(threadId);
  let threadDoc = await threadRef.get();

  // Create thread if it doesn't exist yet
  if (!threadDoc.exists && recipientUid) {
    // Check block-list (Loop 071)
    const senderBlocks = await db
      .collection("userBlocks")
      .doc(senderUid)
      .collection("blockedUsers")
      .doc(recipientUid)
      .get();

    const recipientBlocks = await db
      .collection("userBlocks")
      .doc(recipientUid)
      .collection("blockedUsers")
      .doc(senderUid)
      .get();

    if (senderBlocks.exists || recipientBlocks.exists) {
      throw new HttpsError(
        "permission-denied",
        "blocked-relationship: messaging is blocked between these users.",
      );
    }

    const now = new Date().toISOString();
    await threadRef.set({
      participants: [senderUid, recipientUid],
      lastMessageAt: now,
      lastMessagePreview: text.substring(0, 100),
      contextType: contextType || "demand",
      contextId: contextId || "",
      createdAt: now,
    });

    threadDoc = await threadRef.get();
  } else if (threadDoc.exists) {
    // Check block-list for existing thread participants
    const participants: string[] = threadDoc.data()?.participants || [];
    const otherUid = participants.find((p) => p !== senderUid);

    if (otherUid) {
      const senderBlocks = await db
        .collection("userBlocks")
        .doc(senderUid)
        .collection("blockedUsers")
        .doc(otherUid)
        .get();

      const recipientBlocks = await db
        .collection("userBlocks")
        .doc(otherUid)
        .collection("blockedUsers")
        .doc(senderUid)
        .get();

      if (senderBlocks.exists || recipientBlocks.exists) {
        throw new HttpsError(
          "permission-denied",
          "blocked-relationship: messaging is blocked between these users.",
        );
      }
    }
  }

  const now = new Date().toISOString();
  const msgRef = threadRef.collection("messages").doc();

  await msgRef.set({
    threadId,
    senderUid,
    text,
    sentAt: now,
    readBy: [senderUid],
  });

  await threadRef.update({
    lastMessageAt: now,
    lastMessagePreview: text.substring(0, 100),
  });

  return { success: true, messageId: msgRef.id, threadId };
});
