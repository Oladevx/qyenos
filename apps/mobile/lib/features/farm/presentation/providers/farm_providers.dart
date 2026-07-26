// QYENOS — Farm Presentation Providers: Farm Notifiers
// Loops 076-090: Riverpod state providers managing FarmDraft, Farm Stepper, and active farms list.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_draft.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';

final farmDraftProvider =
    StateNotifierProvider<FarmDraftNotifier, FarmDraft>((ref) {
  return FarmDraftNotifier();
});

class FarmDraftNotifier extends StateNotifier<FarmDraft> {
  FarmDraftNotifier() : super(const FarmDraft());

  void updateNameAndType(String name, FarmType type) {
    state = state.copyWith(name: name, type: type);
  }

  void updateLocation(double lat, double lng) {
    state = state.copyWith(lat: lat, lng: lng);
  }

  void updateBoundary(List<LatLngPoint> boundary) {
    state = state.copyWith(boundary: boundary);
  }

  void updateSize(double sizeHectares, String unitPref) {
    state = state.copyWith(
      sizeHectares: sizeHectares,
      sizeUnitPreference: unitPref,
    );
  }

  void reset() {
    state = const FarmDraft();
  }
}

final stepperStepProvider = StateProvider<int>((ref) => 0);

final farmsListProvider =
    StateNotifierProvider<FarmsListNotifier, AsyncValue<List<Farm>>>((ref) {
  return FarmsListNotifier();
});

class FarmsListNotifier extends StateNotifier<AsyncValue<List<Farm>>> {
  FarmsListNotifier()
      : super(
          const AsyncValue.data([
            Farm(
              id: 'farm-001',
              ownerUid: 'dev-authenticated-user',
              name: 'Kano Cassava Estate',
              type: FarmType.smallholder,
              lat: 12.0022,
              lng: 8.5920,
              geohash: 's07t0q1',
              sizeHectares: 2.5,
              countryCode: 'NG',
            ),
          ]),
        );

  Future<void> addFarm(Farm farm) async {
    final current = state.value ?? [];
    state = AsyncValue.data([...current, farm]);
  }

  Future<void> updateFarm(Farm farm) async {
    final current = state.value ?? [];
    final updated = current.map((f) => f.id == farm.id ? farm : f).toList();
    state = AsyncValue.data(updated);
  }

  Future<void> deleteFarm(String farmId) async {
    final current = state.value ?? [];
    final updated = current.where((f) => f.id != farmId).toList();
    state = AsyncValue.data(updated);
  }
}
