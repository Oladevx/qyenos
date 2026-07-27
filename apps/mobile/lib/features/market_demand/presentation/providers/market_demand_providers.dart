// QYENOS — Market Demand Riverpod Providers
// Loop 196–223: Riverpod state providers for demands, reservations, matching agent, and filters.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/features/market_demand/data/repositories/firestore_buyer_demand_repository.dart';
import 'package:qyenos/features/market_demand/data/repositories/firestore_demand_reservation_repository.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';
import 'package:qyenos/features/market_demand/domain/repositories/demand_reservation_repository.dart';
import 'package:qyenos/features/market_demand/domain/usecases/create_demand.dart';
import 'package:qyenos/features/market_demand/domain/usecases/get_demands_near_farm.dart';
import 'package:qyenos/features/market_demand/domain/usecases/get_reservations_for_farmer.dart';
import 'package:qyenos/features/market_demand/domain/usecases/publish_demand.dart';
import 'package:qyenos/features/market_demand/domain/usecases/reserve_demand_supply.dart';

final buyerDemandRepositoryProvider = Provider<BuyerDemandRepository>((ref) {
  return FirestoreBuyerDemandRepository();
});

final demandReservationRepositoryProvider =
    Provider<DemandReservationRepository>((ref) {
  return FirestoreDemandReservationRepository();
});

final createDemandUseCaseProvider = Provider<CreateDemand>((ref) {
  return CreateDemand(ref.watch(buyerDemandRepositoryProvider));
});

final publishDemandUseCaseProvider = Provider<PublishDemand>((ref) {
  return PublishDemand(ref.watch(buyerDemandRepositoryProvider));
});

final getDemandsNearFarmUseCaseProvider = Provider<GetDemandsNearFarm>((ref) {
  return GetDemandsNearFarm(ref.watch(buyerDemandRepositoryProvider));
});

final reserveDemandSupplyUseCaseProvider = Provider<ReserveDemandSupply>((ref) {
  return ReserveDemandSupply(ref.watch(demandReservationRepositoryProvider));
});

final getReservationsForFarmerUseCaseProvider =
    Provider<GetReservationsForFarmer>((ref) {
  return GetReservationsForFarmer(ref.watch(demandReservationRepositoryProvider));
});

// Filter state
class DemandFilterState {
  const DemandFilterState({
    this.cropId,
    this.minPrice,
    this.radiusKm = 50.0,
    this.sortOption = 'distance',
  });

  final String? cropId;
  final double? minPrice;
  final double radiusKm;
  final String sortOption;

  DemandFilterState copyWith({
    String? cropId,
    double? minPrice,
    double? radiusKm,
    String? sortOption,
  }) {
    return DemandFilterState(
      cropId: cropId ?? this.cropId,
      minPrice: minPrice ?? this.minPrice,
      radiusKm: radiusKm ?? this.radiusKm,
      sortOption: sortOption ?? this.sortOption,
    );
  }
}

final demandFilterStateProvider =
    StateProvider<DemandFilterState>((ref) => const DemandFilterState());

// Active demands family provider
final nearbyDemandsProvider =
    FutureProvider.family<List<BuyerDemand>, String>((ref, farmId) async {
  final useCase = ref.watch(getDemandsNearFarmUseCaseProvider);
  final filter = ref.watch(demandFilterStateProvider);

  final result = await useCase.execute(
    lat: 9.0765,
    lng: 7.3986,
    radiusKm: filter.radiusKm,
    cropId: filter.cropId,
    minPrice: filter.minPrice,
    sortOption: filter.sortOption,
  );

  return result.fold((failure) => [], (demands) => demands);
});

// Farmer reservations provider
final farmerReservationsProvider =
    FutureProvider.family<List<DemandReservation>, String>((ref, farmerUid) async {
  final useCase = ref.watch(getReservationsForFarmerUseCaseProvider);
  final result = await useCase.execute(farmerUid);
  return result.fold((failure) => [], (list) => list);
});
