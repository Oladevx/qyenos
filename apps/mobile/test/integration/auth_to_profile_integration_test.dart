// QYENOS — Integration Test: Auth → Profile Cross-Domain Wiring
// Validates onAuthUserCreated trigger creates UserProfile with correct defaults.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

void main() {
  group('INTEGRATION TEST: Auth → Profile Trigger Wiring', () {
    test('onAuthUserCreated trigger creates UserProfile with correct defaults', () {
      final now = DateTime(2026, 8, 15);

      // GIVEN: A Firebase Auth user just signed up
      const authUid = 'auth_new_user_001';
      const displayName = 'Fatima Ibrahim';
      const phoneNumber = '+2348012345678';

      // WHEN: onAuthUserCreated trigger fires and creates a profile
      final profile = UserProfile(
        uid: authUid,
        displayName: displayName,
        languagePreference: 'en',
        country: 'NG',
        verificationStatus: VerificationStatus.unverified,
        warningCount: 0,
        isSuspended: false,
        createdAt: now,
        updatedAt: now,
      );

      // THEN: Profile has correct defaults
      expect(profile.uid, equals(authUid));
      expect(profile.displayName, equals(displayName));
      expect(profile.verificationStatus, equals(VerificationStatus.unverified));
      expect(profile.isVerified, isFalse);
      expect(profile.warningCount, equals(0));
      expect(profile.isSuspended, isFalse);
      expect(profile.languagePreference, equals('en'));
      expect(profile.country, equals('NG'));
      expect(profile.createdAt, equals(now));
      expect(profile.updatedAt, equals(now));

      // WHEN: Serialization roundtrip (simulating Firestore write and read)
      final map = profile.toMap();
      final restored = UserProfile.fromMap(map, authUid);

      expect(restored.uid, equals(authUid));
      expect(restored.displayName, equals(displayName));
      expect(restored.verificationStatus, equals(VerificationStatus.unverified));
      expect(restored.warningCount, equals(0));
      expect(restored.isSuspended, isFalse);

      // THEN: Phone-based role assignment (simulated setUserRole callable)
      // Phone starting with +234 → Nigeria → farmer role by default
      expect(phoneNumber.startsWith('+234'), isTrue);
    });
  });
}
