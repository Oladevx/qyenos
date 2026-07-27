// QYENOS — Demand Reservation Domain Entity
// Loop 202: Data shape linking farmer supply commitments to buyer demands.

enum ReservationStatus { reserved, fulfilled, cancelled }

class DemandReservation {
  const DemandReservation({
    required this.reservationId,
    required this.demandId,
    required this.farmId,
    required this.farmerUid,
    required this.buyerUid,
    required this.quantityKg,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.cropName,
    this.pricePerKg,
    this.fulfilledAt,
    this.cancelledAt,
  });

  factory DemandReservation.fromMap(Map<String, dynamic> map, String reservationId) {
    final rawStatus = map['status'] as String? ?? 'reserved';
    final status = ReservationStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => ReservationStatus.reserved,
    );

    return DemandReservation(
      reservationId: reservationId,
      demandId: map['demandId'] as String? ?? '',
      farmId: map['farmId'] as String? ?? '',
      farmerUid: map['farmerUid'] as String? ?? '',
      buyerUid: map['buyerUid'] as String? ?? '',
      quantityKg: (map['quantityKg'] as num?)?.toDouble() ?? 0.0,
      status: status,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      cropName: map['cropName'] as String?,
      pricePerKg: (map['pricePerKg'] as num?)?.toDouble(),
      fulfilledAt: map['fulfilledAt'] != null
          ? DateTime.tryParse(map['fulfilledAt'] as String)
          : null,
      cancelledAt: map['cancelledAt'] != null
          ? DateTime.tryParse(map['cancelledAt'] as String)
          : null,
    );
  }

  final String reservationId;
  final String demandId;
  final String farmId;
  final String farmerUid;
  final String buyerUid;
  final double quantityKg;
  final ReservationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? cropName;
  final double? pricePerKg;
  final DateTime? fulfilledAt;
  final DateTime? cancelledAt;

  bool get isFulfilled => status == ReservationStatus.fulfilled;
  bool get isCancelled => status == ReservationStatus.cancelled;
  bool get isActive => status == ReservationStatus.reserved;

  double get estimatedTotalPayout => (pricePerKg ?? 0.0) * quantityKg;

  Map<String, dynamic> toMap() {
    return {
      'demandId': demandId,
      'farmId': farmId,
      'farmerUid': farmerUid,
      'buyerUid': buyerUid,
      'quantityKg': quantityKg,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (cropName != null) 'cropName': cropName,
      if (pricePerKg != null) 'pricePerKg': pricePerKg,
      if (fulfilledAt != null) 'fulfilledAt': fulfilledAt!.toIso8601String(),
      if (cancelledAt != null) 'cancelledAt': cancelledAt!.toIso8601String(),
    };
  }

  DemandReservation copyWith({
    String? reservationId,
    String? demandId,
    String? farmId,
    String? farmerUid,
    String? buyerUid,
    double? quantityKg,
    ReservationStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? cropName,
    double? pricePerKg,
    DateTime? fulfilledAt,
    DateTime? cancelledAt,
  }) {
    return DemandReservation(
      reservationId: reservationId ?? this.reservationId,
      demandId: demandId ?? this.demandId,
      farmId: farmId ?? this.farmId,
      farmerUid: farmerUid ?? this.farmerUid,
      buyerUid: buyerUid ?? this.buyerUid,
      quantityKg: quantityKg ?? this.quantityKg,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      cropName: cropName ?? this.cropName,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      fulfilledAt: fulfilledAt ?? this.fulfilledAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }
}
