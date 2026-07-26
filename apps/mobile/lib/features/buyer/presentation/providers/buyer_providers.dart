// QYENOS — Buyer Presentation Providers: Buyer Notifiers
// Loops 101–114: Riverpod state providers managing BuyerDraft, BuyerProfile, and Team Members.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/features/buyer/domain/entities/buyer_draft.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_profile.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_team_member.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';

// ── Stepper Step Index ───────────────────────────────────────
final buyerStepperStepProvider = StateProvider<int>((ref) => 0);

// ── Buyer Draft Provider ─────────────────────────────────────
final buyerDraftProvider =
    StateNotifierProvider<BuyerDraftNotifier, BuyerDraft>((ref) {
  return BuyerDraftNotifier();
});

class BuyerDraftNotifier extends StateNotifier<BuyerDraft> {
  BuyerDraftNotifier() : super(const BuyerDraft());

  void updateBuyerType(BuyerType type, {String? otherDescription}) {
    state = state.copyWith(
      type: type,
      otherTypeDescription: type == BuyerType.other ? otherDescription : null,
    );
  }

  void updateBusinessProfile({
    required String businessName,
    String? businessDescription,
    String? registrationNumber,
    String? primaryContactName,
  }) {
    state = state.copyWith(
      businessName: businessName,
      businessDescription: businessDescription,
      registrationNumber: registrationNumber,
      primaryContactName: primaryContactName,
    );
  }

  void updateLocation({
    required double lat,
    required double lng,
    required double sourcingRadiusKm,
    required String geohash,
  }) {
    state = state.copyWith(
      lat: lat,
      lng: lng,
      sourcingRadiusKm: sourcingRadiusKm,
      geohash: geohash,
    );
  }

  void reset() {
    state = const BuyerDraft();
  }
}

// ── Buyer Profile Provider ───────────────────────────────────
final buyerProfileProvider =
    StateNotifierProvider<BuyerProfileNotifier, AsyncValue<BuyerProfile?>>((ref) {
  return BuyerProfileNotifier();
});

class BuyerProfileNotifier extends StateNotifier<AsyncValue<BuyerProfile?>> {
  BuyerProfileNotifier() : super(const AsyncValue.data(null));

  Future<void> saveBuyerProfile(BuyerProfile profile) async {
    state = const AsyncValue.loading();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    state = AsyncValue.data(profile);
  }

  Future<void> updateProfile(BuyerProfile profile) async {
    state = const AsyncValue.loading();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    state = AsyncValue.data(profile);
  }
}

// ── Buyer Team Members Provider ──────────────────────────────
final buyerTeamMembersProvider = StateNotifierProvider<
    BuyerTeamMembersNotifier, AsyncValue<List<BuyerTeamMember>>>((ref) {
  return BuyerTeamMembersNotifier();
});

class BuyerTeamMembersNotifier
    extends StateNotifier<AsyncValue<List<BuyerTeamMember>>> {
  BuyerTeamMembersNotifier() : super(const AsyncValue.data([]));

  Future<void> addMember(BuyerTeamMember member) async {
    final current = state.value ?? [];
    state = AsyncValue.data([...current, member]);
  }

  Future<void> removeMember(String memberUid) async {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((m) => m.memberUid != memberUid).toList());
  }
}
