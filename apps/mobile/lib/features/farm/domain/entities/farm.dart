// QYENOS — Farm Domain: Farm Entity
// Loop 082: Domain entity for persisted farm records.

import 'package:equatable/equatable.dart';
import 'package:qyenos/features/farm/domain/entities/farm_draft.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';

class Farm extends Equatable {
  const Farm({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.type,
    required this.lat,
    required this.lng,
    required this.geohash,
    required this.sizeHectares,
    this.boundary = const [],
    this.countryCode = 'NG',
    this.coverPhotoUrl,
    this.coverPhotoThumbnailUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerUid;
  final String name;
  final FarmType type;
  final double lat;
  final double lng;
  final String geohash;
  final double sizeHectares;
  final List<LatLngPoint> boundary;
  final String countryCode;
  final String? coverPhotoUrl;
  final String? coverPhotoThumbnailUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Farm copyWith({
    String? id,
    String? ownerUid,
    String? name,
    FarmType? type,
    double? lat,
    double? lng,
    String? geohash,
    double? sizeHectares,
    List<LatLngPoint>? boundary,
    String? countryCode,
    String? coverPhotoUrl,
    String? coverPhotoThumbnailUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Farm(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      name: name ?? this.name,
      type: type ?? this.type,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      geohash: geohash ?? this.geohash,
      sizeHectares: sizeHectares ?? this.sizeHectares,
      boundary: boundary ?? this.boundary,
      countryCode: countryCode ?? this.countryCode,
      coverPhotoUrl: coverPhotoUrl ?? this.coverPhotoUrl,
      coverPhotoThumbnailUrl: coverPhotoThumbnailUrl ?? this.coverPhotoThumbnailUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerUid': ownerUid,
      'name': name,
      'type': type.name,
      'lat': lat,
      'lng': lng,
      'geohash': geohash,
      'sizeHectares': sizeHectares,
      'boundary': boundary.map((p) => p.toMap()).toList(),
      'countryCode': countryCode,
      'coverPhotoUrl': coverPhotoUrl,
      'coverPhotoThumbnailUrl': coverPhotoThumbnailUrl,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Farm.fromMap(Map<String, dynamic> map, String docId) {
    final bList = (map['boundary'] as List<dynamic>?)
            ?.map((e) => LatLngPoint.fromMap(e as Map<String, dynamic>))
            .toList() ??
        [];

    final typeStr = map['type'] as String? ?? 'smallholder';
    final farmType = FarmType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => FarmType.smallholder,
    );

    return Farm(
      id: docId,
      ownerUid: map['ownerUid'] as String? ?? '',
      name: map['name'] as String? ?? 'Unnamed Farm',
      type: farmType,
      lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (map['lng'] as num?)?.toDouble() ?? 0.0,
      geohash: map['geohash'] as String? ?? '',
      sizeHectares: (map['sizeHectares'] as num?)?.toDouble() ?? 1.0,
      boundary: bList,
      countryCode: map['countryCode'] as String? ?? 'NG',
      coverPhotoUrl: map['coverPhotoUrl'] as String?,
      coverPhotoThumbnailUrl: map['coverPhotoThumbnailUrl'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ownerUid,
        name,
        type,
        lat,
        lng,
        geohash,
        sizeHectares,
        boundary,
        countryCode,
        coverPhotoUrl,
        coverPhotoThumbnailUrl,
        createdAt,
        updatedAt,
      ];
}
