// QYENOS — Cloud Function: respondToCalendarCollaboratorInvite
// Loop 194: Accept or decline a calendar collaboration invite.
// On acceptance: writes collaborator entry (task-completion-write only).

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

export const respondToCalendarCollaboratorInvite = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'Must be authenticated.',
      );
    }

    const { inviteId, response } = data as {
      inviteId: string;
      response: 'accepted' | 'declined';
    };

    if (!inviteId || !['accepted', 'declined'].includes(response)) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        "inviteId and response ('accepted' or 'declined') are required.",
      );
    }

    const inviteRef = db
      .collection('calendarCollaboratorInvites')
      .doc(inviteId);
    const inviteDoc = await inviteRef.get();

    if (!inviteDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Invite not found.');
    }

    const invite = inviteDoc.data()!;

    if (invite.toUid !== context.auth.uid) {
      throw new functions.https.HttpsError(
        'permission-denied',
        'Only the invited user can respond.',
      );
    }

    if (invite.status !== 'pending') {
      return {
        success: false,
        message: `Invite already ${invite.status}.`,
      };
    }

    // Update invite status
    await inviteRef.update({ status: response });

    if (response === 'accepted') {
      // Write collaborator entry — role: 'task_completer' (NOT full manager)
      await db
        .collection('calendarCollaborators')
        .doc(invite.farmId)
        .collection('calendars')
        .doc(invite.calendarId)
        .collection('collaborators')
        .doc(context.auth.uid)
        .set(
          {
            uid: context.auth.uid,
            addedAt: new Date().toISOString(),
            role: 'task_completer',
          },
          { merge: true },
        );

      // Notify the farm owner
      const farmDoc = await db
        .collection('farms')
        .doc(invite.farmId)
        .get();
      const ownerId: string = farmDoc.data()?.ownerId;

      if (ownerId) {
        const ownerDoc = await db.collection('users').doc(ownerId).get();
        const fcmToken: string | null =
          ownerDoc.data()?.fcmToken ?? null;

        if (fcmToken) {
          const responderDoc = await db
            .collection('users')
            .doc(context.auth.uid)
            .get();
          const responderName =
            responderDoc.data()?.displayName ?? 'A collaborator';

          await admin.messaging().send({
            token: fcmToken,
            notification: {
              title: '🤝 Collaboration Accepted',
              body: `${responderName} accepted your calendar collaboration invite.`,
            },
            data: {
              type: 'calendar_collaborator_accepted',
              farmId: invite.farmId,
              calendarId: invite.calendarId,
            },
          });
        }
      }
    }

    return {
      success: true,
      response,
      message:
        response === 'accepted'
          ? 'You now have access to this planting calendar.'
          : 'Invitation declined.',
    };
  },
);
