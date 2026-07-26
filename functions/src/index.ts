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
