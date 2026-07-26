// QYENOS — Crop Domain Entities: CropCalendarEntry & Crop
// Loop 141 & 142: Crop calendar reference data model and agro-ecological zone planting windows.

class GrowthStage {
  const GrowthStage({
    required this.name,
    required this.startDayOffset,
    required this.endDayOffset,
  });

  factory GrowthStage.fromMap(Map<String, dynamic> map) {
    return GrowthStage(
      name: map['name'] as String? ?? '',
      startDayOffset: map['startDayOffset'] as int? ?? 0,
      endDayOffset: map['endDayOffset'] as int? ?? 30,
    );
  }

  final String name;
  final int startDayOffset;
  final int endDayOffset;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'startDayOffset': startDayOffset,
      'endDayOffset': endDayOffset,
    };
  }
}

class CropCalendarEntry {
  const CropCalendarEntry({
    required this.cropId,
    required this.cropName,
    required this.zoneCode,
    required this.plantingWindowStartMonth,
    required this.plantingWindowEndMonth,
    required this.growthDurationDays,
    required this.stages,
  });

  factory CropCalendarEntry.fromMap(Map<String, dynamic> map, String cropId) {
    return CropCalendarEntry(
      cropId: cropId,
      cropName: map['cropName'] as String? ?? 'Maize',
      zoneCode: map['zoneCode'] as String? ?? 'guinea_savanna',
      plantingWindowStartMonth: map['plantingWindowStartMonth'] as int? ?? 4,
      plantingWindowEndMonth: map['plantingWindowEndMonth'] as int? ?? 6,
      growthDurationDays: map['growthDurationDays'] as int? ?? 90,
      stages: (map['stages'] as List<dynamic>?)
              ?.map((item) => GrowthStage.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  final String cropId;
  final String cropName;
  final String zoneCode;
  final int plantingWindowStartMonth;
  final int plantingWindowEndMonth;
  final int growthDurationDays;
  final List<GrowthStage> stages;

  Map<String, dynamic> toMap() {
    return {
      'cropName': cropName,
      'zoneCode': zoneCode,
      'plantingWindowStartMonth': plantingWindowStartMonth,
      'plantingWindowEndMonth': plantingWindowEndMonth,
      'growthDurationDays': growthDurationDays,
      'stages': stages.map((s) => s.toMap()).toList(),
    };
  }
}
