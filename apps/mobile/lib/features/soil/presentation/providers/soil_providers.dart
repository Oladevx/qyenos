// QYENOS — Soil Presentation Providers: SoilProviders
// Loop 130 & 132: Riverpod notifier & providers for SoilProfile management.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/features/soil/domain/entities/soil_profile.dart';

class SoilProfileNotifier extends StateNotifier<AsyncValue<SoilProfile>> {
  SoilProfileNotifier() : super(const AsyncValue.loading()) {
    loadSoilProfile('dev-farm-1');
  }

  Future<void> loadSoilProfile(String farmId) async {
    state = const AsyncValue.loading();
    await Future<void>.delayed(const Duration(milliseconds: 300));

    // Regional estimate default for regional geo-lookup fallback (Loop 132)
    final estimate = SoilProfile(
      farmId: farmId,
      source: SoilSource.regionalEstimate,
      ph: 6.2,
      nitrogenPpm: 38.0,
      phosphorusPpm: 18.0,
      potassiumPpm: 110.0,
      organicMatterPercent: 2.1,
      soilType: SoilType.loamy,
      updatedAt: DateTime.now(),
    );

    state = AsyncValue.data(estimate);
  }

  Future<void> updateProfile(SoilProfile profile) async {
    state = const AsyncValue.loading();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    state = AsyncValue.data(profile);
  }
}

final soilProfileProvider = StateNotifierProvider<SoilProfileNotifier, AsyncValue<SoilProfile>>((ref) {
  final activeFarmId = ref.watch(activeFarmIdProvider) ?? 'dev-farm-1';
  final notifier = SoilProfileNotifier();
  notifier.loadSoilProfile(activeFarmId);
  return notifier;
});
