// QYENOS — Buyer Domain: BuyerProfile Entity & Model
// Loop 105: Domain entity for persisted buyer business profile matching users/{uid}.buyerDetails schema.

import 'package:equatable/equatable.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

class BuyerProfile extends Equatable {
  const BuyerProfile({
    required this.uid,
    required this.type,
    this.otherTypeDescription,
    required this.businessName,
    this.businessDescription,
    this.registrationNumber,
    this.primaryContactName,
    required this.lat,
    required this.lng,
    required this.sourcingRadiusKm,
    required this.geohash,
    this.businessVerificationStatus = VerificationStatus.unverified,
    this.completedTransactions = 0,
    this.reliabilityScore,
    this.averagePaymentTimeDays,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final BuyerType type;
  final String? otherTypeDescription;
  final String businessName;
  final String? businessDescription;
  final String? registrationNumber;
  final String? primaryContactName;
  final double lat;
  final double lng;
  final double sourcingRadiusKm;
  final String geohash;
  final VerificationStatus businessVerificationStatus;

  // Loop 111 & 112: Reliability & Purchase aggregates
  final int completedTransactions;
  final double? reliabilityScore;
  final double? averagePaymentTimeDays;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  BuyerProfile copyWith({
    String? uid,
    BuyerType? type,
    String? otherTypeDescription,
    String? businessName,
    String? businessDescription,
    String? registrationNumber,
    String? primaryContactName,
    double? lat,
    double? lng,
    double? sourcingRadiusKm,
    String? geohash,
    VerificationStatus? businessVerificationStatus,
    int? completedTransactions,
    double? reliabilityScore,
    double? averagePaymentTimeDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BuyerProfile(
      uid: uid ?? this.uid,
      type: type ?? this.type,
      otherTypeDescription: otherTypeDescription ?? this.otherTypeDescription,
      businessName: businessName ?? this.businessName,
      businessDescription: businessDescription ?? this.businessDescription,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      primaryContactName: primaryContactName ?? this.primaryContactName,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      sourcingRadiusKm: sourcingRadiusKm ?? this.sourcingRadiusKm,
      geohash: geohash ?? this.geohash,
      businessVerificationStatus: businessVerificationStatus ?? this.businessVerificationStatus,
      completedTransactions: completedTransactions ?? this.completedTransactions,
      reliabilityScore: reliabilityScore ?? this.reliabilityScore,
      averagePaymentTimeDays: averagePaymentTimeDays ?? this.averagePaymentTimeDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'buyerType': type.name,
      'otherTypeDescription': otherTypeDescription,
      'businessName': businessName,
      'businessDescription': businessDescription,
      'registrationNumber': registrationNumber,
      'primaryContactName': primaryContactName,
      'lat': lat,
      'lng': lng,
      'sourcingRadiusKm': sourcingRadiusKm,
      'geohash': geohash,
      'businessVerificationStatus': businessVerificationStatus.name,
      'completedTransactions': completedTransactions,
      'reliabilityScore': reliabilityScore,
      'averagePaymentTimeDays': averagePaymentTimeDays,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory BuyerProfile.fromMap(Map<String, dynamic> map, String uid) {
    return BuyerProfile(
      uid: uid,
      type: BuyerType.values.firstWhere(
        (e) => e.name == map['buyerType'],
        orElse: () => BuyerType.supermarket,
      ),
      otherTypeDescription: map['otherTypeDescription'] as String?,
      businessName: (map['businessName'] as String?) ?? 'Buyer Business',
      businessDescription: map['businessDescription'] as String?,
      registrationNumber: map['registrationNumber'] as String?,
      primaryContactName: map['primaryContactName'] as String?,
      lat: (map['lat'] as num?)?.toDouble() ?? 9.0765,
      lng: (map['lng'] as num?)?.toDouble() ?? 7.3986,
      sourcingRadiusKm: (map['sourcingRadiusKm'] as num?)?.toDouble() ?? 50.0,
      geohash: (map['geohash'] as String?) ?? '',
      businessVerificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.name == map['businessVerificationStatus'],
        orElse: () => VerificationStatus.unverified,
      ),
      completedTransactions: (map['completedTransactions'] as int?) ?? 0,
      reliabilityScore: (map['reliabilityScore'] as num?)?.toDouble(),
      averagePaymentTimeDays: (map['averagePaymentTimeDays'] as num?)?.toDouble(),
      createdAt: map['createdAt'] != null ? DateTime.tryParse(map['createdAt'] as String) : null,
      updatedAt: map['updatedAt'] != null ? DateTime.tryParse(map['updatedAt'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        type,
        otherTypeDescription,
        businessName,
        businessDescription,
        registrationNumber,
        primaryContactName,
        lat,
        lng,
        sourcingRadiusKm,
        geohash,
        businessVerificationStatus,
        completedTransactions,
        reliabilityScore,
        averagePaymentTimeDays,
        createdAt,
        updatedAt,
      ];
}
