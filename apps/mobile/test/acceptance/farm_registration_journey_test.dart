// QYENOS — Acceptance Test: Farm Registration Journey
// BDD Journey: User Signup → Farm Registration Draft → Soil Profile → Farm Finalization

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/soil/domain/entities/soil_profile.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';
import 'package:qyenos/features/farm/domain/entities/farm_draft.dart';

void main() {
  group('ACCEPTANCE TEST: Farm Registration Journey', () {
    test('BDD Scenario: Complete farm registration from signup to soil profile attachment', () {
      // 1. GIVEN: A new user has signed up (simulated UserProfile)
      final now = DateTime(2026, 8, 1);
      final profile = UserProfile(
        uid: 'farmer_001',
        displayName: 'Adamu Musa',
        languagePreference: 'en',
        country: 'NG',
        state: 'Kaduna',
        verificationStatus: VerificationStatus.unverified,
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.uid, isNotEmpty);
      expect(profile.isVerified, isFalse);
      expect(profile.verificationStatus, equals(VerificationStatus.unverified));

      // 2. WHEN: User creates a farm registration
      final farm = Farm(
        id: 'farm_001',
        ownerUid: profile.uid,
        name: 'Adamu Maize Farm',
        type: FarmType.smallholder,
        lat: 10.5167,
        lng: 7.4333,
        geohash: 's1b2c3d4e',
        sizeHectares: 3.5,
        countryCode: 'NG',
        createdAt: now,
        updatedAt: now,
      );

      // THEN: Farm entity is valid
      expect(farm.ownerUid, equals(profile.uid));
      expect(farm.sizeHectares, greaterThan(0));
      expect(farm.geohash.length, greaterThanOrEqualTo(9));
      expect(farm.type, equals(FarmType.smallholder));

      // 3. WHEN: Soil profile is attached to the farm
      final soil = SoilProfile(
        farmId: farm.id,
        source: SoilSource.manual,
        ph: 6.2,
        nitrogenPpm: 48.0,
        phosphorusPpm: 22.0,
        potassiumPpm: 135.0,
        organicMatterPercent: 3.1,
        soilType: SoilType.loamy,
        updatedAt: now,
      );

      // THEN: Soil profile is correctly associated
      expect(soil.farmId, equals(farm.id));
      expect(soil.ph, greaterThan(0));
      expect(soil.ph, lessThan(14));
      expect(soil.soilType, equals(SoilType.loamy));

      // 4. WHEN: Serialization roundtrip (toMap → fromMap)
      final farmMap = farm.toMap();
      final restoredFarm = Farm.fromMap(farmMap, farm.id);
      expect(restoredFarm.name, equals(farm.name));
      expect(restoredFarm.sizeHectares, equals(farm.sizeHectares));
      expect(restoredFarm.type, equals(farm.type));

      final soilMap = soil.toMap();
      final restoredSoil = SoilProfile.fromMap(soilMap, soil.farmId);
      expect(restoredSoil.ph, equals(soil.ph));
      expect(restoredSoil.nitrogenPpm, equals(soil.nitrogenPpm));

      // 5. WHEN: Profile is updated to verified
      final verifiedProfile = profile.copyWith(
        verificationStatus: VerificationStatus.verified,
        updatedAt: now.add(const Duration(hours: 1)),
      );
      expect(verifiedProfile.isVerified, isTrue);
      expect(verifiedProfile.updatedAt!.isAfter(profile.createdAt!), isTrue);
    });
  });
}
