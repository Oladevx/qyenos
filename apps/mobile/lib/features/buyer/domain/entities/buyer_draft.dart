// QYENOS — Buyer Domain: BuyerDraft Entity
// Loop 101: In-progress transient buyer setup draft held in memory & local cache.

import 'package:equatable/equatable.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';

class BuyerDraft extends Equatable {
  const BuyerDraft({
    this.type = BuyerType.supermarket,
    this.otherTypeDescription,
    this.businessName = '',
    this.businessDescription,
    this.registrationNumber,
    this.primaryContactName,
    this.lat = 9.0765, // Default Abuja, Nigeria
    this.lng = 7.3986,
    this.sourcingRadiusKm = 50.0,
    this.geohash = '',
  });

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

  BuyerDraft copyWith({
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
  }) {
    return BuyerDraft(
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
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'otherTypeDescription': otherTypeDescription,
      'businessName': businessName,
      'businessDescription': businessDescription,
      'registrationNumber': registrationNumber,
      'primaryContactName': primaryContactName,
      'lat': lat,
      'lng': lng,
      'sourcingRadiusKm': sourcingRadiusKm,
      'geohash': geohash,
    };
  }

  factory BuyerDraft.fromMap(Map<String, dynamic> map) {
    return BuyerDraft(
      type: BuyerType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => BuyerType.supermarket,
      ),
      otherTypeDescription: map['otherTypeDescription'] as String?,
      businessName: (map['businessName'] as String?) ?? '',
      businessDescription: map['businessDescription'] as String?,
      registrationNumber: map['registrationNumber'] as String?,
      primaryContactName: map['primaryContactName'] as String?,
      lat: (map['lat'] as num?)?.toDouble() ?? 9.0765,
      lng: (map['lng'] as num?)?.toDouble() ?? 7.3986,
      sourcingRadiusKm: (map['sourcingRadiusKm'] as num?)?.toDouble() ?? 50.0,
      geohash: (map['geohash'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [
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
      ];
}
