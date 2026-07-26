// QYENOS — Farm Domain: FarmDraft Entity
// Loop 076 & 090: In-progress transient farm setup draft held in memory & local storage cache.

import 'package:equatable/equatable.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';

class LatLngPoint extends Equatable {
  const LatLngPoint(this.lat, this.lng);

  final double lat;
  final double lng;

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng};

  factory LatLngPoint.fromMap(Map<String, dynamic> map) {
    return LatLngPoint(
      (map['lat'] as num).toDouble(),
      (map['lng'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [lat, lng];
}

class FarmDraft extends Equatable {
  const FarmDraft({
    this.name = '',
    this.type = FarmType.smallholder,
    this.lat = 12.0022, // Default Kano, NG reference point
    this.lng = 8.5920,
    this.boundary = const [],
    this.sizeHectares = 1.0,
    this.sizeUnitPreference = 'hectares',
  });

  final String name;
  final FarmType type;
  final double lat;
  final double lng;
  final List<LatLngPoint> boundary;
  final double sizeHectares;
  final String sizeUnitPreference;

  FarmDraft copyWith({
    String? name,
    FarmType? type,
    double? lat,
    double? lng,
    List<LatLngPoint>? boundary,
    double? sizeHectares,
    String? sizeUnitPreference,
  }) {
    return FarmDraft(
      name: name ?? this.name,
      type: type ?? this.type,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      boundary: boundary ?? this.boundary,
      sizeHectares: sizeHectares ?? this.sizeHectares,
      sizeUnitPreference: sizeUnitPreference ?? this.sizeUnitPreference,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name,
      'lat': lat,
      'lng': lng,
      'boundary': boundary.map((p) => p.toMap()).toList(),
      'sizeHectares': sizeHectares,
      'sizeUnitPreference': sizeUnitPreference,
    };
  }

  factory FarmDraft.fromMap(Map<String, dynamic> map) {
    final bList = (map['boundary'] as List<dynamic>?)
            ?.map((e) => LatLngPoint.fromMap(e as Map<String, dynamic>))
            .toList() ??
        [];

    final typeStr = map['type'] as String? ?? 'smallholder';
    final farmType = FarmType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => FarmType.smallholder,
    );

    return FarmDraft(
      name: map['name'] as String? ?? '',
      type: farmType,
      lat: (map['lat'] as num?)?.toDouble() ?? 12.0022,
      lng: (map['lng'] as num?)?.toDouble() ?? 8.5920,
      boundary: bList,
      sizeHectares: (map['sizeHectares'] as num?)?.toDouble() ?? 1.0,
      sizeUnitPreference: map['sizeUnitPreference'] as String? ?? 'hectares',
    );
  }

  @override
  List<Object?> get props => [
        name,
        type,
        lat,
        lng,
        boundary,
        sizeHectares,
        sizeUnitPreference,
      ];
}
