// QYENOS — Scheduled Function: sendPlantingTaskReminders
// Loop 185: Daily scheduled task reminder alerts with deduplication (lastReminderSentAt).

import { onSchedule } from "firebase-functions/v2/scheduler";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const sendPlantingTaskReminders = onSchedule({
  schedule: "every 24 hours",
}, async () => {
  const now = new Date();
  const todayStr = now.toISOString().split("T")[0];

  const farmsSnap = await db.collection("plantingCalendars").get();

  for (const farmDoc of farmsSnap.docs) {
    const farmId = farmDoc.id;
    const calsSnap = await farmDoc.ref.collection("calendars").where("status", "==", "active").get();

    for (const calDoc of calsSnap.docs) {
      const calData = calDoc.data();
      const tasks = (calData.tasks as any[]) || [];

      for (const task of tasks) {
        if (!task.completed && task.dueDate) {
          const taskDueStr = task.dueDate.split("T")[0];

          if (taskDueStr === todayStr && task.lastReminderSentAt !== todayStr) {
            // Find farm owner UID
            const farmInfoDoc = await db.collection("farms").doc(farmId).get();
            const ownerUid = farmInfoDoc.data()?.ownerId;

            if (ownerUid) {
              await db
                .collection("users")
                .doc(ownerUid)
                .collection("notifications")
                .add({
                  title: `Task Due Today: ${task.title}`,
                  body: `Your task "${task.title}" for ${calData.cropName || "crop"} is due today.`,
                  type: "planting_task_due",
                  farmId,
                  calendarId: calDoc.id,
                  taskId: task.taskId,
                  createdAt: now.toISOString(),
                  read: false,
                });

              task.lastReminderSentAt = todayStr;
              await calDoc.ref.update({ tasks, updatedAt: now.toISOString() });
              console.log(`Sent reminder for task ${task.taskId} on calendar ${calDoc.id}`);
            }
          }
        }
      }
    }
  }
});
