// QYENOS — Cloud Function: generatePlantingCalendar
// Loop 181: Callable function generating a 10-stage cultivation schedule.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const generatePlantingCalendar = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be authenticated to generate a planting calendar.",
    );
  }

  const { farmId, cropId, startDate } = request.data || {};
  if (!farmId || !cropId || !startDate) {
    throw new HttpsError(
      "invalid-argument",
      "farmId, cropId, and startDate are required.",
    );
  }

  const start = new Date(startDate);
  const now = new Date().toISOString();

  // Baseline 10 agricultural cultivation stages
  const stages = [
    { title: "Land Preparation & Tillage", offsetDays: 0, durationDays: 7, category: "Preparation" },
    { title: "Soil Testing & Basal Fertilization", offsetDays: 7, durationDays: 3, category: "Soil" },
    { title: "Seed Sowing & Planting", offsetDays: 10, durationDays: 4, category: "Planting" },
    { title: "First Weeding & Thinning", offsetDays: 24, durationDays: 5, category: "Maintenance" },
    { title: "Vegetative Nitrogen Top-Dressing", offsetDays: 35, durationDays: 3, category: "Fertilization" },
    { title: "Pest & Disease Scouting", offsetDays: 50, durationDays: 7, category: "Protection" },
    { title: "Flowering / Tasseling Irrigation", offsetDays: 65, durationDays: 10, category: "Irrigation" },
    { title: "Grain Fill & Maturity Inspection", offsetDays: 85, durationDays: 5, category: "Inspection" },
    { title: "Harvesting & Field Sorting", offsetDays: 105, durationDays: 7, category: "Harvest" },
    { title: "Post-Harvest Drying & Bagging", offsetDays: 112, durationDays: 5, category: "PostHarvest" },
  ];

  const tasks = stages.map((stage, idx) => {
    const taskStart = new Date(start.getTime() + stage.offsetDays * 86400000);
    const taskDue = new Date(taskStart.getTime() + stage.durationDays * 86400000);

    return {
      taskId: `task_${idx + 1}`,
      title: stage.title,
      description: `Recommended cultivation task for ${cropId} stage ${idx + 1}.`,
      dueDate: taskDue.toISOString(),
      startDate: taskStart.toISOString(),
      completed: false,
      completedAt: null,
      category: stage.category,
      orderIndex: idx,
    };
  });

  const calRef = db
    .collection("plantingCalendars")
    .doc(farmId)
    .collection("calendars")
    .doc();

  const calendarData = {
    calendarId: calRef.id,
    farmId,
    cropId,
    cropName: cropId.charAt(0).toUpperCase() + cropId.slice(1),
    startDate: start.toISOString(),
    expectedHarvestDate: new Date(start.getTime() + 120 * 86400000).toISOString(),
    status: "active",
    tasks,
    createdAt: now,
    updatedAt: now,
  };

  await calRef.set(calendarData);

  return { success: true, calendarId: calRef.id, calendar: calendarData };
});
