// QYENOS — Cloud Function: respondToCalendarCollaboratorInvite
// Loop 194: Responds to a calendar collaborator invitation.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const respondToCalendarCollaboratorInvite = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated.",
    );
  }

  const { inviteId, response } = request.data || {};
  const uid = request.auth.uid;

  if (!inviteId || !response || !["accepted", "declined"].includes(response)) {
    throw new HttpsError(
      "invalid-argument",
      "inviteId and valid response ('accepted'/'declined') are required.",
    );
  }

  const inviteRef = db.collection("calendarCollaboratorInvites").doc(inviteId);
  const inviteDoc = await inviteRef.get();

  if (!inviteDoc.exists) {
    throw new HttpsError("not-found", "Invite not found.");
  }

  const inviteData = inviteDoc.data()!;
  if (inviteData.toUid !== uid) {
    throw new HttpsError(
      "permission-denied",
      "Only the recipient can respond to this invitation.",
    );
  }

  const now = new Date().toISOString();
  await inviteRef.update({
    status: response,
    updatedAt: now,
  });

  if (response === "accepted") {
    const collabRef = db
      .collection("calendarCollaborators")
      .doc(inviteData.farmId)
      .collection("calendars")
      .doc(inviteData.calendarId)
      .collection("collaborators")
      .doc(uid);

    await collabRef.set({
      uid,
      farmId: inviteData.farmId,
      calendarId: inviteData.calendarId,
      role: inviteData.role || "task_completer",
      joinedAt: now,
    });
  }

  return { success: true, inviteId, status: response };
});
