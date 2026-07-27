// QYENOS — Acceptance Test: Buyer Registration Journey
// BDD Journey: Buyer Signup → Company Profile → Team Member → Type Selection → Verification

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_profile.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

void main() {
  group('ACCEPTANCE TEST: Buyer Registration Journey', () {
    test('BDD Scenario: Complete buyer registration from signup to business profile finalization', () {
      final now = DateTime(2026, 8, 1);

      // 1. GIVEN: A new buyer user has signed up
      final profile = UserProfile(
        uid: 'buyer_001',
        displayName: 'Lagos Fresh Foods Ltd',
        languagePreference: 'en',
        country: 'NG',
        verificationStatus: VerificationStatus.unverified,
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.uid, isNotEmpty);
      expect(profile.isVerified, isFalse);

      // 2. WHEN: Buyer creates a business profile
      final buyerProfile = BuyerProfile(
        uid: profile.uid,
        type: BuyerType.supermarket,
        businessName: 'Lagos Fresh Foods Ltd',
        businessDescription: 'Premium supermarket chain sourcing fresh produce.',
        registrationNumber: 'RC-1234567',
        primaryContactName: 'Chidinma Okafor',
        lat: 6.5244,
        lng: 3.3792,
        sourcingRadiusKm: 100.0,
        geohash: 's1b2c3xyz',
        createdAt: now,
        updatedAt: now,
      );

      // THEN: Profile fields are valid
      expect(buyerProfile.uid, equals(profile.uid));
      expect(buyerProfile.type, equals(BuyerType.supermarket));
      expect(buyerProfile.sourcingRadiusKm, greaterThan(0));
      expect(buyerProfile.geohash, isNotEmpty);
      expect(buyerProfile.completedTransactions, equals(0));
      expect(buyerProfile.reliabilityScore, isNull);

      // 3. WHEN: Type selection covers all taxonomy
      for (final buyerType in BuyerType.values) {
        final typed = buyerProfile.copyWith(type: buyerType);
        expect(typed.type, equals(buyerType));
      }

      // 4. WHEN: Serialization roundtrip (toMap → fromMap)
      final map = buyerProfile.toMap();
      final restored = BuyerProfile.fromMap(map, buyerProfile.uid);
      expect(restored.businessName, equals(buyerProfile.businessName));
      expect(restored.type, equals(buyerProfile.type));
      expect(restored.sourcingRadiusKm, equals(buyerProfile.sourcingRadiusKm));

      // 5. WHEN: After 10 successful transactions, reliability score is set
      final experiencedBuyer = buyerProfile.copyWith(
        completedTransactions: 10,
        reliabilityScore: 4.7,
        averagePaymentTimeDays: 3.2,
        businessVerificationStatus: VerificationStatus.verified,
        updatedAt: now.add(const Duration(days: 60)),
      );

      expect(experiencedBuyer.completedTransactions, equals(10));
      expect(experiencedBuyer.reliabilityScore, equals(4.7));
      expect(experiencedBuyer.businessVerificationStatus, equals(VerificationStatus.verified));
    });
  });
}
