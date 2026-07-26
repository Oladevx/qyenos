// QYENOS — Profile Feature Unit Tests
// Tests for Loop 056-075 (UserProfile model, ProfileNotifier, ProfileCompletenessCalculator).

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/features/profile/domain/entities/user_profile.dart';
import 'package:qyenos/features/profile/presentation/providers/profile_provider.dart';
import 'package:qyenos/features/profile/presentation/widgets/profile_completeness_card.dart';

void main() {
  group('UserProfile Entity & Model', () {
    test('default instantiation has correct defaults', () {
      const profile = UserProfile(uid: 'user-123');

      expect(profile.uid, equals('user-123'));
      expect(profile.languagePreference, equals('en'));
      expect(profile.country, equals('NG'));
      expect(profile.verificationStatus, equals(VerificationStatus.unverified));
      expect(profile.isVerified, isFalse);
    });

    test('fromMap and toMap round-trip correctly', () {
      final now = DateTime.now();
      final profile = UserProfile(
        uid: 'u1',
        displayName: 'Amina Bello',
        bio: 'Rice Farmer',
        languagePreference: 'ha',
        country: 'NG',
        state: 'Kaduna',
        verificationStatus: VerificationStatus.verified,
        createdAt: now,
      );

      final map = profile.toMap();
      final rehydrated = UserProfile.fromMap(map, 'u1');

      expect(rehydrated.displayName, equals('Amina Bello'));
      expect(rehydrated.bio, equals('Rice Farmer'));
      expect(rehydrated.languagePreference, equals('ha'));
      expect(rehydrated.verificationStatus, equals(VerificationStatus.verified));
      expect(rehydrated.isVerified, isTrue);
    });
  });

  group('ProfileCompletenessCalculator', () {
    test('calculates 0% for empty profile', () {
      const profile = UserProfile(uid: 'u1');
      expect(ProfileCompletenessCalculator.calculate(profile), equals(0.0));
    });

    test('calculates correct partial percentage', () {
      const profile = UserProfile(
        uid: 'u1',
        displayName: 'Musa Sani',
        photoUrl: 'https://example.com/photo.jpg',
      );
      expect(ProfileCompletenessCalculator.calculate(profile), equals(0.60));
    });

    test('calculates 100% for complete verified profile', () {
      const profile = UserProfile(
        uid: 'u1',
        displayName: 'Musa Sani',
        photoUrl: 'https://example.com/photo.jpg',
        bio: 'Cassava Farmer',
        verificationStatus: VerificationStatus.verified,
      );
      expect(ProfileCompletenessCalculator.calculate(profile), equals(1.0));
    });
  });

  group('ProfileNotifier', () {
    test('updateProfile updates state optimistically', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(profileProvider.notifier);
      await notifier.updateProfile(displayName: 'New Name', stateName: 'Abuja');

      final state = container.read(profileProvider).value;
      expect(state?.displayName, equals('New Name'));
      expect(state?.state, equals('Abuja'));
    });
  });
}
