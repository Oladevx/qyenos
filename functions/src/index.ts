// QYENOS — Cloud Functions Main Index

import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

export { onAuthUserCreated } from "./triggers/onAuthUserCreated";
export { setUserRole } from "./callables/setUserRole";
export { deleteAccount } from "./callables/deleteAccount";
export {
  syncPhoneNumberChange,
  validateReferralCode,
  checkOtpRateLimit,
  revokeDeviceSession,
  submitAccountRecoveryRequest,
} from "./callables/auxiliaryAuthCallables";
export { invokeAgent } from "./callables/invokeAgent";
export { notifyUpcomingPlantingSeason } from "./scheduled/notifyUpcomingPlantingSeason";
export { runCropRecommendationEval } from "./scheduled/runCropRecommendationEval";

// Batch 9 Functions
export { generatePlantingCalendar } from "./callables/generatePlantingCalendar";
export { rescheduleCalendar } from "./callables/rescheduleCalendar";
export { inviteCalendarCollaborator } from "./callables/inviteCalendarCollaborator";
export { respondToCalendarCollaboratorInvite } from "./callables/respondToCalendarCollaboratorInvite";
export { sendPlantingTaskReminders } from "./scheduled/sendPlantingTaskReminders";

// Batch 10 Functions (Market Demand & Buyer Matching)
export { getDemandsNearFarm } from "./callables/getDemandsNearFarm";
export { reserveDemandSupply } from "./callables/reserveDemandSupply";
export { publishDemand } from "./callables/publishDemand";
export { closeDemand } from "./callables/closeDemand";
export { markReservationFulfilled } from "./callables/markReservationFulfilled";
export { sendMessage } from "./callables/sendMessage";
export { onDemandPublished } from "./triggers/onDemandPublished";
export { onReservationCreated } from "./triggers/onReservationCreated";
export { expireStaleDemands } from "./scheduled/expireStaleDemands";
