// QYENOS — Cloud Function: rescheduleCalendar
// Loop 189: Shifts future incomplete tasks while preserving historical completion dates.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const rescheduleCalendar = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated.",
    );
  }

  const { farmId, calendarId, newStartDate } = request.data || {};
  if (!farmId || !calendarId || !newStartDate) {
    throw new HttpsError(
      "invalid-argument",
      "farmId, calendarId, and newStartDate are required.",
    );
  }

  const calRef = db
    .collection("plantingCalendars")
    .doc(farmId)
    .collection("calendars")
    .doc(calendarId);

  const doc = await calRef.get();
  if (!doc.exists) {
    throw new HttpsError("not-found", "Calendar not found.");
  }

  const calData = doc.data()!;
  const oldStart = new Date(calData.startDate).getTime();
  const newStart = new Date(newStartDate).getTime();
  const diffMs = newStart - oldStart;

  const tasks = (calData.tasks as any[]).map((task) => {
    // Preserve history of completed tasks
    if (task.completed) {
      return task;
    }

    const taskStart = new Date(new Date(task.startDate).getTime() + diffMs);
    const taskDue = new Date(new Date(task.dueDate).getTime() + diffMs);

    return {
      ...task,
      startDate: taskStart.toISOString(),
      dueDate: taskDue.toISOString(),
    };
  });

  const now = new Date().toISOString();
  await calRef.update({
    startDate: newStartDate,
    tasks,
    updatedAt: now,
  });

  return { success: true, calendarId, tasks };
});
