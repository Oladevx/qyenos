// QYENOS — Marketplace Data: MarketplaceListingModel
// Loop 241: Firestore map serialization for MarketplaceListing.

import 'package:qyenos/features/marketplace/domain/entities/marketplace_listing.dart';

class MarketplaceListingModel extends MarketplaceListing {
  const MarketplaceListingModel({
    required super.listingId,
    required super.farmerUid,
    required super.farmId,
    required super.cropId,
    required super.cropName,
    required super.quantityKg,
    required super.askingPricePerKg,
    required super.harvestDate,
    super.availabilityStatus,
    super.certifications,
    super.photoUrls,
    super.photoThumbnailUrls,
    required super.geohash,
    required super.latitude,
    required super.longitude,
    super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'farmerUid': farmerUid,
      'farmId': farmId,
      'cropId': cropId,
      'cropName': cropName,
      'quantityKg': quantityKg,
      'askingPricePerKg': askingPricePerKg,
      'harvestDate': harvestDate.toIso8601String(),
      'availabilityStatus': availabilityStatus.name,
      'certifications': certifications,
      'photoUrls': photoUrls,
      'photoThumbnailUrls': photoThumbnailUrls,
      'geohash': geohash,
      'location': {'lat': latitude, 'lng': longitude},
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MarketplaceListingModel.fromMap(Map<String, dynamic> map, String id) {
    final loc = (map['location'] as Map<String, dynamic>?) ?? {};

    return MarketplaceListingModel(
      listingId: id,
      farmerUid: map['farmerUid'] as String? ?? '',
      farmId: map['farmId'] as String? ?? '',
      cropId: map['cropId'] as String? ?? '',
      cropName: map['cropName'] as String? ?? 'Crop',
      quantityKg: (map['quantityKg'] as num?)?.toDouble() ?? 0.0,
      askingPricePerKg: (map['askingPricePerKg'] as num?)?.toDouble() ?? 0.0,
      harvestDate: DateTime.tryParse(map['harvestDate'] as String? ?? '') ?? DateTime.now(),
      availabilityStatus: AvailabilityStatus.values.firstWhere(
        (e) => e.name == map['availabilityStatus'],
        orElse: () => AvailabilityStatus.available,
      ),
      certifications: List<String>.from(map['certifications'] ?? []),
      photoUrls: List<String>.from(map['photoUrls'] ?? []),
      photoThumbnailUrls: List<String>.from(map['photoThumbnailUrls'] ?? []),
      geohash: map['geohash'] as String? ?? '',
      latitude: (loc['lat'] as num?)?.toDouble() ?? (map['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (loc['lng'] as num?)?.toDouble() ?? (map['lng'] as num?)?.toDouble() ?? 0.0,
      status: ListingStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ListingStatus.draft,
      ),
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
