// QYENOS — Cloud Function: inviteCalendarCollaborator
// Loop 194: Create a calendar collaborator invite for a specific Qyenos user.
// Narrowly scoped — grants read + task-completion-write on ONE calendar only.

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

export const inviteCalendarCollaborator = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'Must be authenticated.',
      );
    }

    const { farmId, calendarId, toEmail } = data as {
      farmId: string;
      calendarId: string;
      toEmail: string;
    };

    if (!farmId || !calendarId || !toEmail) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'farmId, calendarId, and toEmail are required.',
      );
    }

    // Authorization: verify caller owns the farm
    const farmDoc = await db.collection('farms').doc(farmId).get();
    if (!farmDoc.exists || farmDoc.data()?.ownerId !== context.auth.uid) {
      throw new functions.https.HttpsError(
        'permission-denied',
        'You do not own this farm.',
      );
    }

    // Resolve email → uid
    const usersQuery = await db
      .collection('users')
      .where('email', '==', toEmail)
      .limit(1)
      .get();

    if (usersQuery.empty) {
      return {
        success: false,
        message:
          "We couldn't find a QYENOS account with that email. They may need to sign up first.",
      };
    }

    const toUid = usersQuery.docs[0].id;

    if (toUid === context.auth.uid) {
      return {
        success: false,
        message: "You can't invite yourself as a collaborator.",
      };
    }

    // Create the invite
    const inviteRef = db.collection('calendarCollaboratorInvites').doc();
    await inviteRef.set({
      farmId,
      calendarId,
      fromUid: context.auth.uid,
      toUid,
      status: 'pending',
      createdAt: new Date().toISOString(),
    });

    // Notify the invitee
    const inviteeDoc = await db.collection('users').doc(toUid).get();
    const fcmToken: string | null =
      inviteeDoc.data()?.fcmToken ?? null;

    if (fcmToken) {
      const calendarDoc = await db
        .collection('plantingCalendars')
        .doc(farmId)
        .collection('calendars')
        .doc(calendarId)
        .get();

      const cropName = calendarDoc.data()?.cropName ?? 'a planting calendar';

      await admin.messaging().send({
        token: fcmToken,
        notification: {
          title: '🌱 Calendar Collaboration Invite',
          body: `You've been invited to collaborate on ${cropName} calendar.`,
        },
        data: {
          type: 'calendar_collaborator_invite',
          inviteId: inviteRef.id,
        },
      });
    }

    return {
      success: true,
      inviteId: inviteRef.id,
      message: `Invitation sent to ${toEmail}`,
    };
  },
);
