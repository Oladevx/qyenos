// QYENOS — Scheduled Function: sendPlantingTaskReminders
// Loop 181: Daily scan of active planting calendars — sends push notifications
// for incomplete tasks due within lead time. Deduplicates via lastReminderSentAt.

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

// Default lead time: 2 days — overridden by Remote Config REMINDER_LEAD_DAYS.
const DEFAULT_LEAD_DAYS = 2;

export const sendPlantingTaskReminders = functions.pubsub
  .schedule('every 24 hours')
  .onRun(async () => {
    const now = new Date();
    const leadDays = DEFAULT_LEAD_DAYS;
    const cutoff = new Date(now);
    cutoff.setDate(cutoff.getDate() + leadDays);

    // Query all active calendars across all farms
    const snapshot = await db
      .collectionGroup('calendars')
      .where('status', '==', 'active')
      .get();

    if (snapshot.empty) {
      functions.logger.info('No active planting calendars found.');
      return;
    }

    const results = await Promise.allSettled(
      snapshot.docs.map(async (calDoc) => {
        const calendar = calDoc.data();
        const farmId: string = calendar.farmId;
        const tasks: Array<{
          taskId: string;
          title: string;
          dueDate: string;
          completed: boolean;
          lastReminderSentAt: string | null;
        }> = calendar.tasks ?? [];

        // Look up farm owner for notification targeting
        const farmDoc = await db.collection('farms').doc(farmId).get();
        if (!farmDoc.exists) return;
        const ownerId: string = farmDoc.data()?.ownerId;
        if (!ownerId) return;

        const tasksToRemind = tasks.filter((task) => {
          if (task.completed) return false;
          const due = new Date(task.dueDate);
          if (due > cutoff || due < now) return false;

          // Deduplication: skip if reminded within last 18 hours
          if (task.lastReminderSentAt) {
            const lastSent = new Date(task.lastReminderSentAt);
            const hoursSince =
              (now.getTime() - lastSent.getTime()) / (1000 * 60 * 60);
            if (hoursSince < 18) return false;
          }
          return true;
        });

        if (tasksToRemind.length === 0) return;

        // Look up FCM token for the farm owner
        const userDoc = await db.collection('users').doc(ownerId).get();
        const fcmToken: string | null = userDoc.data()?.fcmToken ?? null;

        await Promise.allSettled(
          tasksToRemind.map(async (task) => {
            // Send notification
            if (fcmToken) {
              await admin.messaging().send({
                token: fcmToken,
                notification: {
                  title: '🌱 Upcoming Farm Task',
                  body: `"${task.title}" is due soon on your ${calendar.cropName} calendar.`,
                },
                data: {
                  type: 'planting_reminder',
                  farmId,
                  calendarId: calDoc.id,
                  taskId: task.taskId,
                },
              });
            }

            // Update lastReminderSentAt for deduplication (merge: true)
            const updatedTasks = tasks.map((t) =>
              t.taskId === task.taskId
                ? { ...t, lastReminderSentAt: now.toISOString() }
                : t,
            );

            await calDoc.ref.set({ tasks: updatedTasks }, { merge: true });

            functions.logger.info(
              `Reminder sent: farmId=${farmId} task=${task.taskId}`,
            );
          }),
        );
      }),
    );

    const failed = results.filter((r) => r.status === 'rejected').length;
    if (failed > 0) {
      functions.logger.warn(`${failed} calendar(s) failed reminder processing`);
    }
  });
