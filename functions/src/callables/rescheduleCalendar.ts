// QYENOS — Cloud Function: rescheduleCalendar
// Loop 182: Callable that shifts a calendar's startDate, recomputing
// dueDate for all INCOMPLETE tasks while preserving completed task status.

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

export const rescheduleCalendar = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'Must be authenticated.',
      );
    }

    const { farmId, calendarId, newStartDate } = data as {
      farmId: string;
      calendarId: string;
      newStartDate: string;
    };

    if (!farmId || !calendarId || !newStartDate) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'farmId, calendarId, and newStartDate are required.',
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

    const calendarRef = db
      .collection('plantingCalendars')
      .doc(farmId)
      .collection('calendars')
      .doc(calendarId);

    const calendarDoc = await calendarRef.get();
    if (!calendarDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Calendar not found.');
    }

    const calendar = calendarDoc.data()!;
    const newStart = new Date(newStartDate);
    const originalStartDate =
      calendar.originalStartDate ?? calendar.startDate;

    const updatedTasks = (calendar.tasks ?? []).map(
      (task: {
        completed: boolean;
        stageOrder: number;
        dueDate: string;
        [key: string]: unknown;
      }) => {
        if (task.completed) {
          // Preserve completed tasks — date shift shouldn't erase work done
          return task;
        }

        // Recompute dueDate based on stageOrder offset from new start
        const newDueDate = new Date(newStart);
        newDueDate.setDate(newDueDate.getDate() + task.stageOrder * 7);

        return {
          ...task,
          dueDate: newDueDate.toISOString(),
        };
      },
    );

    const updatedCalendar = {
      ...calendar,
      startDate: newStartDate,
      originalStartDate, // preserved — never overwritten after first generation
      tasks: updatedTasks,
    };

    await calendarRef.set(updatedCalendar, { merge: true });

    return {
      success: true,
      calendarId,
      calendar: updatedCalendar,
    };
  },
);
