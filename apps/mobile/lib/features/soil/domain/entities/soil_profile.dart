// QYENOS — Soil Domain Entities: SoilProfile
// Loop 130: Soil profile entity and Firestore model (pH, NPK, organic matter, soil type).

enum SoilSource {
  manual('Manual Lab Test'),
  regionalEstimate('Regional Estimate');

  const SoilSource(this.displayName);
  final String displayName;
}

enum SoilType {
  sandy('Sandy'),
  loamy('Loamy (Ideal)'),
  clay('Clay'),
  silty('Silty'),
  peaty('Peaty');

  const SoilType(this.displayName);
  final String displayName;
}

class SoilProfile {
  const SoilProfile({
    required this.farmId,
    required this.source,
    required this.ph,
    required this.nitrogenPpm,
    required this.phosphorusPpm,
    required this.potassiumPpm,
    required this.organicMatterPercent,
    required this.soilType,
    required this.updatedAt,
  });

  factory SoilProfile.fromMap(Map<String, dynamic> map, String farmId) {
    return SoilProfile(
      farmId: farmId,
      source: SoilSource.values.firstWhere(
        (s) => s.name == map['source'],
        orElse: () => SoilSource.regionalEstimate,
      ),
      ph: (map['ph'] as num?)?.toDouble() ?? 6.5,
      nitrogenPpm: (map['nitrogenPpm'] as num?)?.toDouble() ?? 45.0,
      phosphorusPpm: (map['phosphorusPpm'] as num?)?.toDouble() ?? 25.0,
      potassiumPpm: (map['potassiumPpm'] as num?)?.toDouble() ?? 120.0,
      organicMatterPercent: (map['organicMatterPercent'] as num?)?.toDouble() ?? 2.5,
      soilType: SoilType.values.firstWhere(
        (t) => t.name == map['soilType'],
        orElse: () => SoilType.loamy,
      ),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  final String farmId;
  final SoilSource source;
  final double ph;
  final double nitrogenPpm;
  final double phosphorusPpm;
  final double potassiumPpm;
  final double organicMatterPercent;
  final SoilType soilType;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'source': source.name,
      'ph': ph,
      'nitrogenPpm': nitrogenPpm,
      'phosphorusPpm': phosphorusPpm,
      'potassiumPpm': potassiumPpm,
      'organicMatterPercent': organicMatterPercent,
      'soilType': soilType.name,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  SoilProfile copyWith({
    SoilSource? source,
    double? ph,
    double? nitrogenPpm,
    double? phosphorusPpm,
    double? potassiumPpm,
    double? organicMatterPercent,
    SoilType? soilType,
    DateTime? updatedAt,
  }) {
    return SoilProfile(
      farmId: farmId,
      source: source ?? this.source,
      ph: ph ?? this.ph,
      nitrogenPpm: nitrogenPpm ?? this.nitrogenPpm,
      phosphorusPpm: phosphorusPpm ?? this.phosphorusPpm,
      potassiumPpm: potassiumPpm ?? this.potassiumPpm,
      organicMatterPercent: organicMatterPercent ?? this.organicMatterPercent,
      soilType: soilType ?? this.soilType,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
