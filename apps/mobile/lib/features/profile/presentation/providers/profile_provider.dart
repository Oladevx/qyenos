// QYENOS — Profile Presentation: Profile Provider
// Loops 056-063: Riverpod StateNotifier managing user profile state and updates.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

final profileProvider =
    StateNotifierProvider<ProfileNotifier, AsyncValue<UserProfile>>((ref) {
  return ProfileNotifier();
});

class ProfileNotifier extends StateNotifier<AsyncValue<UserProfile>> {
  ProfileNotifier()
      : super(
          const AsyncValue.data(
            UserProfile(
              uid: 'dev-authenticated-user',
              displayName: 'Alhaji Musa Sani',
              bio: 'Cassava & Maize Producer, Kano State',
              languagePreference: 'en',
              country: 'NG',
              state: 'Kano',
            ),
          ),
        );

  Future<void> updateProfile({
    String? displayName,
    String? bio,
    String? photoUrl,
    String? stateName,
  }) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(
      displayName: displayName ?? current.displayName,
      bio: bio ?? current.bio,
      photoUrl: photoUrl ?? current.photoUrl,
      state: stateName ?? current.state,
      updatedAt: DateTime.now(),
    );

    // Optimistic UI update
    state = AsyncValue.data(updated);
  }

  Future<void> setLanguage(String langCode) async {
    final current = state.value;
    if (current == null) return;

    state = AsyncValue.data(current.copyWith(languagePreference: langCode));
  }
}
