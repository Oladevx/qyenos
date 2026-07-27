// QYENOS — Historical Yield Entities: HistoricalYieldEntry
// Loop 159: Domain entity for historical yield reference data by crop, zone, and year.

class HistoricalYieldEntry {
  const HistoricalYieldEntry({
    required this.cropId,
    required this.zoneCode,
    required this.year,
    required this.averageYieldPerHectare,
    required this.dataQuality,
    required this.source,
  });

  factory HistoricalYieldEntry.fromMap(Map<String, dynamic> map) {
    return HistoricalYieldEntry(
      cropId: map['cropId'] as String? ?? '',
      zoneCode: map['zoneCode'] as String? ?? 'guinea_savanna',
      year: map['year'] as int? ?? 2023,
      averageYieldPerHectare:
          (map['averageYieldPerHectare'] as num?)?.toDouble() ?? 2000.0,
      dataQuality: map['dataQuality'] as String? ?? 'estimated',
      source: map['source'] as String? ?? 'FAOSTAT',
    );
  }

  final String cropId;
  final String zoneCode;
  final int year;
  final double averageYieldPerHectare;
  final String dataQuality; // 'reported' | 'estimated'
  final String source;

  Map<String, dynamic> toMap() {
    return {
      'cropId': cropId,
      'zoneCode': zoneCode,
      'year': year,
      'averageYieldPerHectare': averageYieldPerHectare,
      'dataQuality': dataQuality,
      'source': source,
    };
  }
}
