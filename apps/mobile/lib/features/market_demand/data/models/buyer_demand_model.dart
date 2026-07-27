// QYENOS — Buyer Demand Model
// Loop 196: Data model extension for Firestore serialization.

import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';

class BuyerDemandModel extends BuyerDemand {
  const BuyerDemandModel({
    required super.demandId,
    required super.buyerUid,
    required super.cropId,
    required super.cropName,
    required super.quantityKg,
    required super.pricePerKg,
    required super.pickupLocation,
    required super.harvestWindowStart,
    required super.harvestWindowEnd,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.qualityRequirements,
    super.reservedQuantityKg,
    super.buyerName,
    super.buyerVerificationBadge,
    super.buyerReliabilityScore,
  });

  factory BuyerDemandModel.fromMap(Map<String, dynamic> map, String demandId) {
    final base = BuyerDemand.fromMap(map, demandId);
    return BuyerDemandModel(
      demandId: base.demandId,
      buyerUid: base.buyerUid,
      cropId: base.cropId,
      cropName: base.cropName,
      quantityKg: base.quantityKg,
      pricePerKg: base.pricePerKg,
      pickupLocation: base.pickupLocation,
      harvestWindowStart: base.harvestWindowStart,
      harvestWindowEnd: base.harvestWindowEnd,
      status: base.status,
      createdAt: base.createdAt,
      updatedAt: base.updatedAt,
      qualityRequirements: base.qualityRequirements,
      reservedQuantityKg: base.reservedQuantityKg,
      buyerName: base.buyerName,
      buyerVerificationBadge: base.buyerVerificationBadge,
      buyerReliabilityScore: base.buyerReliabilityScore,
    );
  }

  factory BuyerDemandModel.fromEntity(BuyerDemand entity) {
    return BuyerDemandModel(
      demandId: entity.demandId,
      buyerUid: entity.buyerUid,
      cropId: entity.cropId,
      cropName: entity.cropName,
      quantityKg: entity.quantityKg,
      pricePerKg: entity.pricePerKg,
      pickupLocation: entity.pickupLocation,
      harvestWindowStart: entity.harvestWindowStart,
      harvestWindowEnd: entity.harvestWindowEnd,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      qualityRequirements: entity.qualityRequirements,
      reservedQuantityKg: entity.reservedQuantityKg,
      buyerName: entity.buyerName,
      buyerVerificationBadge: entity.buyerVerificationBadge,
      buyerReliabilityScore: entity.buyerReliabilityScore,
    );
  }
}
