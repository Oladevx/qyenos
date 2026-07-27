// QYENOS — Demand Reservation Model
// Loop 202: Data model extension for Firestore serialization.

import 'package:qyenos/features/market_demand/domain/entities/demand_reservation.dart';

class DemandReservationModel extends DemandReservation {
  const DemandReservationModel({
    required super.reservationId,
    required super.demandId,
    required super.farmId,
    required super.farmerUid,
    required super.buyerUid,
    required super.quantityKg,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.cropName,
    super.pricePerKg,
    super.fulfilledAt,
    super.cancelledAt,
  });

  factory DemandReservationModel.fromMap(Map<String, dynamic> map, String reservationId) {
    final base = DemandReservation.fromMap(map, reservationId);
    return DemandReservationModel(
      reservationId: base.reservationId,
      demandId: base.demandId,
      farmId: base.farmId,
      farmerUid: base.farmerUid,
      buyerUid: base.buyerUid,
      quantityKg: base.quantityKg,
      status: base.status,
      createdAt: base.createdAt,
      updatedAt: base.updatedAt,
      cropName: base.cropName,
      pricePerKg: base.pricePerKg,
      fulfilledAt: base.fulfilledAt,
      cancelledAt: base.cancelledAt,
    );
  }

  factory DemandReservationModel.fromEntity(DemandReservation entity) {
    return DemandReservationModel(
      reservationId: entity.reservationId,
      demandId: entity.demandId,
      farmId: entity.farmId,
      farmerUid: entity.farmerUid,
      buyerUid: entity.buyerUid,
      quantityKg: entity.quantityKg,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      cropName: entity.cropName,
      pricePerKg: entity.pricePerKg,
      fulfilledAt: entity.fulfilledAt,
      cancelledAt: entity.cancelledAt,
    );
  }
}
