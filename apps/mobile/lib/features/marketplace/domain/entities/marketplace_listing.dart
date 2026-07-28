// QYENOS — Marketplace Domain: MarketplaceListing Entity
// Loop 241: Structured record of farmer produce listings available for sale.

enum ListingStatus { draft, published, closed, expired }
enum AvailabilityStatus { available, reserved, sold, expired }

class MarketplaceListing {
  const MarketplaceListing({
    required this.listingId,
    required this.farmerUid,
    required this.farmId,
    required this.cropId,
    required this.cropName,
    required this.quantityKg,
    required this.askingPricePerKg,
    required this.harvestDate,
    this.availabilityStatus = AvailabilityStatus.available,
    this.certifications = const [],
    this.photoUrls = const [],
    this.photoThumbnailUrls = const [],
    required this.geohash,
    required this.latitude,
    required this.longitude,
    this.status = ListingStatus.draft,
    required this.createdAt,
    required this.updatedAt,
  });

  final String listingId;
  final String farmerUid;
  final String farmId;
  final String cropId;
  final String cropName;
  final double quantityKg;
  final double askingPricePerKg;
  final DateTime harvestDate;
  final AvailabilityStatus availabilityStatus;
  final List<String> certifications;
  final List<String> photoUrls;
  final List<String> photoThumbnailUrls;
  final String geohash;
  final double latitude;
  final double longitude;
  final ListingStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isPublished => status == ListingStatus.published;
  bool get isAvailable => availabilityStatus == AvailabilityStatus.available;
  double get totalValueNgn => quantityKg * askingPricePerKg;

  MarketplaceListing copyWith({
    String? listingId,
    String? farmerUid,
    String? farmId,
    String? cropId,
    String? cropName,
    double? quantityKg,
    double? askingPricePerKg,
    DateTime? harvestDate,
    AvailabilityStatus? availabilityStatus,
    List<String>? certifications,
    List<String>? photoUrls,
    List<String>? photoThumbnailUrls,
    String? geohash,
    double? latitude,
    double? longitude,
    ListingStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MarketplaceListing(
      listingId: listingId ?? this.listingId,
      farmerUid: farmerUid ?? this.farmerUid,
      farmId: farmId ?? this.farmId,
      cropId: cropId ?? this.cropId,
      cropName: cropName ?? this.cropName,
      quantityKg: quantityKg ?? this.quantityKg,
      askingPricePerKg: askingPricePerKg ?? this.askingPricePerKg,
      harvestDate: harvestDate ?? this.harvestDate,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      certifications: certifications ?? this.certifications,
      photoUrls: photoUrls ?? this.photoUrls,
      photoThumbnailUrls: photoThumbnailUrls ?? this.photoThumbnailUrls,
      geohash: geohash ?? this.geohash,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
