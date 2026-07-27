// QYENOS — Cloud Function: generatePlantingCalendar
// Loop 177: Callable that produces a deterministic, dated task schedule
// from cropCalendars reference data. Handles year-wrap and missing-data cases.

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

interface TaskEntry {
  taskId: string;
  title: string;
  description: string;
  dueDate: string;
  stage: string;
  stageOrder: number;
  completed: boolean;
  completedAt: string | null;
  lastReminderSentAt: string | null;
  stageTips: string[];
}

interface CalendarDoc {
  calendarId: string;
  farmId: string;
  cropId: string;
  cropName: string;
  startDate: string;
  originalStartDate: string;
  status: 'active' | 'completed' | 'abandoned';
  season: string;
  generatedAt: string;
  tasks: TaskEntry[];
}

export const generatePlantingCalendar = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'Must be authenticated.',
      );
    }

    const { farmId, cropId, cropName, startDate } = data as {
      farmId: string;
      cropId: string;
      cropName: string;
      startDate: string;
    };

    if (!farmId || !cropId || !startDate) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'farmId, cropId, and startDate are required.',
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

    // Look up cropCalendars reference data for this crop
    // Zone lookup: use farm's agro_zone field if available
    const zone = farmDoc.data()?.agro_zone ?? 'default';
    const cropCalendarRef = await db
      .collection('cropCalendars')
      .where('cropId', '==', cropId)
      .where('zone', 'in', [zone, 'default'])
      .limit(1)
      .get();

    const start = new Date(startDate);

    let tasks: TaskEntry[];

    if (cropCalendarRef.empty) {
      // Honest missing-data signal rather than silent failure (Loop 177 spec)
      return {
        success: false,
        dataAvailable: false,
        message: `We don't have detailed calendar data for ${cropName} yet. Using a general farming schedule instead.`,
        calendarId: null,
      };
    }

    const cropCalData = cropCalendarRef.docs[0].data();
    const stages: Array<{
      title: string;
      description: string;
      dayOffset: number;
      stageTips: string[];
    }> = cropCalData.stages ?? [];

    tasks = stages.map((stage, index) => {
      // Year-wrap safe: Date arithmetic handles Dec→Jan correctly
      const dueDate = new Date(start);
      dueDate.setDate(dueDate.getDate() + stage.dayOffset);

      return {
        taskId: `task_${index}_${Date.now()}`,
        title: stage.title,
        description: stage.description ?? '',
        dueDate: dueDate.toISOString(),
        stage: stage.title,
        stageOrder: index,
        completed: false,
        completedAt: null,
        lastReminderSentAt: null,
        stageTips: stage.stageTips ?? [],
      };
    });

    // Create and persist the calendar document
    const calendarRef = db
      .collection('plantingCalendars')
      .doc(farmId)
      .collection('calendars')
      .doc();

    const calendar: CalendarDoc = {
      calendarId: calendarRef.id,
      farmId,
      cropId,
      cropName: cropName ?? cropCalData.cropName ?? cropId,
      startDate,
      originalStartDate: startDate,
      status: 'active',
      season: `${start.getFullYear()} Season`,
      generatedAt: new Date().toISOString(),
      tasks,
    };

    await calendarRef.set(calendar, { merge: true });

    return {
      success: true,
      dataAvailable: true,
      calendarId: calendarRef.id,
      calendar,
    };
  },
);
