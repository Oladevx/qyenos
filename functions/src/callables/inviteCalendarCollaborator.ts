// QYENOS — Cloud Function: inviteCalendarCollaborator
// Loop 194: Invites a collaborator with task_completer role scoping.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const inviteCalendarCollaborator = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated.",
    );
  }

  const { farmId, calendarId, collaboratorEmail } = request.data || {};
  const fromUid = request.auth.uid;

  if (!farmId || !calendarId || !collaboratorEmail) {
    throw new HttpsError(
      "invalid-argument",
      "farmId, calendarId, and collaboratorEmail are required.",
    );
  }

  const usersSnap = await db
    .collection("users")
    .where("email", "==", collaboratorEmail)
    .limit(1)
    .get();

  if (usersSnap.empty) {
    throw new HttpsError(
      "not-found",
      "No user found with the provided email address.",
    );
  }

  const targetUserDoc = usersSnap.docs[0];
  const toUid = targetUserDoc.id;
  const now = new Date().toISOString();

  const inviteRef = db.collection("calendarCollaboratorInvites").doc();
  const inviteData = {
    inviteId: inviteRef.id,
    farmId,
    calendarId,
    fromUid,
    toUid,
    role: "task_completer",
    status: "pending",
    createdAt: now,
    updatedAt: now,
  };

  await inviteRef.set(inviteData);

  return { success: true, inviteId: inviteRef.id, invite: inviteData };
});
