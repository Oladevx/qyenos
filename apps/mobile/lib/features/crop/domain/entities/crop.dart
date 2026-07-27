// QYENOS — Crop Domain Entities: Crop
// Loop 146: Expanded crop database schema with typical yield, input cost, water requirement, soil pH range, and local common names.

class WaterRequirement {
  static const String low = 'low';
  static const String medium = 'medium';
  static const String high = 'high';
}

class Crop {
  const Crop({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.description,
    required this.commonNames,
    required this.typicalYieldPerHectare,
    required this.typicalInputCostPerHectare,
    required this.waterRequirement,
    required this.soilPhMin,
    required this.soilPhMax,
  });

  factory Crop.fromMap(Map<String, dynamic> map, String id) {
    return Crop(
      id: id,
      name: map['name'] as String? ?? 'Unknown Crop',
      category: map['category'] as String? ?? 'Staple',
      imageUrl: map['imageUrl'] as String? ?? '',
      description: map['description'] as String? ?? '',
      commonNames: (map['commonNames'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          const {},
      typicalYieldPerHectare:
          (map['typicalYieldPerHectare'] as num?)?.toDouble() ?? 0.0,
      typicalInputCostPerHectare:
          (map['typicalInputCostPerHectare'] as num?)?.toDouble() ?? 0.0,
      waterRequirement:
          map['waterRequirement'] as String? ?? WaterRequirement.medium,
      soilPhMin: (map['soilPhMin'] as num?)?.toDouble() ?? 5.5,
      soilPhMax: (map['soilPhMax'] as num?)?.toDouble() ?? 7.5,
    );
  }

  final String id;
  final String name;
  final String category;
  final String imageUrl;
  final String description;
  final Map<String, String> commonNames;
  final double typicalYieldPerHectare;
  final double typicalInputCostPerHectare;
  final String waterRequirement;
  final double soilPhMin;
  final double soilPhMax;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'imageUrl': imageUrl,
      'description': description,
      'commonNames': commonNames,
      'typicalYieldPerHectare': typicalYieldPerHectare,
      'typicalInputCostPerHectare': typicalInputCostPerHectare,
      'waterRequirement': waterRequirement,
      'soilPhMin': soilPhMin,
      'soilPhMax': soilPhMax,
    };
  }

  Crop copyWith({
    String? id,
    String? name,
    String? category,
    String? imageUrl,
    String? description,
    Map<String, String>? commonNames,
    double? typicalYieldPerHectare,
    double? typicalInputCostPerHectare,
    String? waterRequirement,
    double? soilPhMin,
    double? soilPhMax,
  }) {
    return Crop(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      commonNames: commonNames ?? this.commonNames,
      typicalYieldPerHectare:
          typicalYieldPerHectare ?? this.typicalYieldPerHectare,
      typicalInputCostPerHectare:
          typicalInputCostPerHectare ?? this.typicalInputCostPerHectare,
      waterRequirement: waterRequirement ?? this.waterRequirement,
      soilPhMin: soilPhMin ?? this.soilPhMin,
      soilPhMax: soilPhMax ?? this.soilPhMax,
    );
  }
}
