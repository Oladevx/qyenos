// QYENOS — Buyer Demand Domain Entity
// Loop 196: Core data shape for buyer purchase requests.
// Loop 213: Extended with structured quality requirements (grade, size, certification).

enum DemandStatus { draft, published, fulfilled, expired, closed }

class PickupLocation {
  const PickupLocation({
    required this.lat,
    required this.lng,
    required this.geohash,
    this.address,
  });

  factory PickupLocation.fromMap(Map<String, dynamic> map) {
    return PickupLocation(
      lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (map['lng'] as num?)?.toDouble() ?? 0.0,
      geohash: map['geohash'] as String? ?? '',
      address: map['address'] as String?,
    );
  }

  final double lat;
  final double lng;
  final String geohash;
  final String? address;

  Map<String, dynamic> toMap() {
    return {
      'lat': lat,
      'lng': lng,
      'geohash': geohash,
      if (address != null) 'address': address,
    };
  }
}

class QualityRequirements {
  const QualityRequirements({
    this.grade = 'Any',
    this.sizeSpecification,
    this.certificationRequired = false,
    this.certificationType,
    this.notes,
  });

  factory QualityRequirements.fromMap(Map<String, dynamic> map) {
    return QualityRequirements(
      grade: map['grade'] as String? ?? 'Any',
      sizeSpecification: map['sizeSpecification'] as String?,
      certificationRequired: map['certificationRequired'] as bool? ?? false,
      certificationType: map['certificationType'] as String?,
      notes: map['notes'] as String?,
    );
  }

  final String grade; // e.g. "Grade A", "Grade B", "Any"
  final String? sizeSpecification;
  final bool certificationRequired;
  final String? certificationType; // e.g. "Organic", "GlobalGAP"
  final String? notes;

  Map<String, dynamic> toMap() {
    return {
      'grade': grade,
      if (sizeSpecification != null) 'sizeSpecification': sizeSpecification,
      'certificationRequired': certificationRequired,
      if (certificationType != null) 'certificationType': certificationType,
      if (notes != null) 'notes': notes,
    };
  }
}

class BuyerDemand {
  const BuyerDemand({
    required this.demandId,
    required this.buyerUid,
    required this.cropId,
    required this.cropName,
    required this.quantityKg,
    required this.pricePerKg,
    required this.pickupLocation,
    required this.harvestWindowStart,
    required this.harvestWindowEnd,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.qualityRequirements = const QualityRequirements(),
    this.reservedQuantityKg = 0.0,
    this.buyerName,
    this.buyerVerificationBadge,
    this.buyerReliabilityScore,
  });

  factory BuyerDemand.fromMap(Map<String, dynamic> map, String demandId) {
    final rawStatus = map['status'] as String? ?? 'draft';
    final status = DemandStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => DemandStatus.draft,
    );

    return BuyerDemand(
      demandId: demandId,
      buyerUid: map['buyerUid'] as String? ?? '',
      cropId: map['cropId'] as String? ?? '',
      cropName: map['cropName'] as String? ?? 'Crop',
      quantityKg: (map['quantityKg'] as num?)?.toDouble() ?? 0.0,
      pricePerKg: (map['pricePerKg'] as num?)?.toDouble() ?? 0.0,
      pickupLocation: PickupLocation.fromMap(
        (map['pickupLocation'] as Map<String, dynamic>?) ?? {},
      ),
      harvestWindowStart:
          DateTime.tryParse(map['harvestWindowStart'] as String? ?? '') ??
              DateTime.now(),
      harvestWindowEnd:
          DateTime.tryParse(map['harvestWindowEnd'] as String? ?? '') ??
              DateTime.now().add(const Duration(days: 30)),
      status: status,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      qualityRequirements: map['qualityRequirements'] != null
          ? QualityRequirements.fromMap(
              map['qualityRequirements'] as Map<String, dynamic>,
            )
          : const QualityRequirements(),
      reservedQuantityKg:
          (map['reservedQuantityKg'] as num?)?.toDouble() ?? 0.0,
      buyerName: map['buyerName'] as String?,
      buyerVerificationBadge: map['buyerVerificationBadge'] as String?,
      buyerReliabilityScore:
          (map['buyerReliabilityScore'] as num?)?.toDouble(),
    );
  }

  final String demandId;
  final String buyerUid;
  final String cropId;
  final String cropName;
  final double quantityKg;
  final double pricePerKg;
  final PickupLocation pickupLocation;
  final DateTime harvestWindowStart;
  final DateTime harvestWindowEnd;
  final DemandStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final QualityRequirements qualityRequirements;
  final double reservedQuantityKg;
  final String? buyerName;
  final String? buyerVerificationBadge;
  final double? buyerReliabilityScore;

  double get remainingQuantityKg => (quantityKg - reservedQuantityKg).clamp(0.0, quantityKg);
  bool get isFullyReserved => remainingQuantityKg <= 0;
  bool get isPublished => status == DemandStatus.published;
  bool get isExpired => DateTime.now().isAfter(harvestWindowEnd) || status == DemandStatus.expired;

  Map<String, dynamic> toMap() {
    return {
      'buyerUid': buyerUid,
      'cropId': cropId,
      'cropName': cropName,
      'quantityKg': quantityKg,
      'pricePerKg': pricePerKg,
      'pickupLocation': pickupLocation.toMap(),
      'harvestWindowStart': harvestWindowStart.toIso8601String(),
      'harvestWindowEnd': harvestWindowEnd.toIso8601String(),
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'qualityRequirements': qualityRequirements.toMap(),
      'reservedQuantityKg': reservedQuantityKg,
      if (buyerName != null) 'buyerName': buyerName,
      if (buyerVerificationBadge != null)
        'buyerVerificationBadge': buyerVerificationBadge,
      if (buyerReliabilityScore != null)
        'buyerReliabilityScore': buyerReliabilityScore,
    };
  }

  BuyerDemand copyWith({
    String? demandId,
    String? buyerUid,
    String? cropId,
    String? cropName,
    double? quantityKg,
    double? pricePerKg,
    PickupLocation? pickupLocation,
    DateTime? harvestWindowStart,
    DateTime? harvestWindowEnd,
    DemandStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    QualityRequirements? qualityRequirements,
    double? reservedQuantityKg,
    String? buyerName,
    String? buyerVerificationBadge,
    double? buyerReliabilityScore,
  }) {
    return BuyerDemand(
      demandId: demandId ?? this.demandId,
      buyerUid: buyerUid ?? this.buyerUid,
      cropId: cropId ?? this.cropId,
      cropName: cropName ?? this.cropName,
      quantityKg: quantityKg ?? this.quantityKg,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      harvestWindowStart: harvestWindowStart ?? this.harvestWindowStart,
      harvestWindowEnd: harvestWindowEnd ?? this.harvestWindowEnd,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      qualityRequirements: qualityRequirements ?? this.qualityRequirements,
      reservedQuantityKg: reservedQuantityKg ?? this.reservedQuantityKg,
      buyerName: buyerName ?? this.buyerName,
      buyerVerificationBadge:
          buyerVerificationBadge ?? this.buyerVerificationBadge,
      buyerReliabilityScore:
          buyerReliabilityScore ?? this.buyerReliabilityScore,
    );
  }
}
