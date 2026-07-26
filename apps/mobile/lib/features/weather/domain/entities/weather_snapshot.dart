// QYENOS — Weather Domain Entities: WeatherSnapshot
// Loop 122 & 123: Weather snapshot and 7-day forecast entity with Firestore caching model.

class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.tempMinC,
    required this.tempMaxC,
    required this.condition,
    required this.precipitationChancePercent,
  });

  factory ForecastDay.fromMap(Map<String, dynamic> map) {
    return ForecastDay(
      date: map['date'] as String? ?? '',
      tempMinC: (map['tempMinC'] as num?)?.toDouble() ?? 20.0,
      tempMaxC: (map['tempMaxC'] as num?)?.toDouble() ?? 32.0,
      condition: map['condition'] as String? ?? 'Sunny',
      precipitationChancePercent: map['precipitationChance'] as int? ?? 10,
    );
  }

  final String date;
  final double tempMinC;
  final double tempMaxC;
  final String condition;
  final int precipitationChancePercent;

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'tempMinC': tempMinC,
      'tempMaxC': tempMaxC,
      'condition': condition,
      'precipitationChance': precipitationChancePercent,
    };
  }
}

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.geohashPrefix,
    required this.lat,
    required this.lng,
    required this.currentTempC,
    required this.currentCondition,
    required this.humidityPercent,
    required this.windKph,
    required this.forecast,
    required this.fetchedAt,
    required this.expiresAt,
  });

  factory WeatherSnapshot.fromMap(Map<String, dynamic> map, String geohashPrefix) {
    return WeatherSnapshot(
      geohashPrefix: geohashPrefix,
      lat: (map['lat'] as num?)?.toDouble() ?? 9.0765,
      lng: (map['lng'] as num?)?.toDouble() ?? 7.3986,
      currentTempC: (map['currentTempC'] as num?)?.toDouble() ?? 28.0,
      currentCondition: map['currentCondition'] as String? ?? 'Partly Cloudy',
      humidityPercent: map['humidityPercent'] as int? ?? 65,
      windKph: (map['windKph'] as num?)?.toDouble() ?? 12.0,
      forecast: (map['forecast'] as List<dynamic>?)
              ?.map((item) => ForecastDay.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      fetchedAt: DateTime.tryParse(map['fetchedAt'] as String? ?? '') ?? DateTime.now(),
      expiresAt: DateTime.tryParse(map['expiresAt'] as String? ?? '') ??
          DateTime.now().add(const Duration(hours: 3)),
    );
  }

  final String geohashPrefix;
  final double lat;
  final double lng;
  final double currentTempC;
  final String currentCondition;
  final int humidityPercent;
  final double windKph;
  final List<ForecastDay> forecast;
  final DateTime fetchedAt;
  final DateTime expiresAt;

  bool get isStale => DateTime.now().isAfter(expiresAt);

  Map<String, dynamic> toMap() {
    return {
      'lat': lat,
      'lng': lng,
      'currentTempC': currentTempC,
      'currentCondition': currentCondition,
      'humidityPercent': humidityPercent,
      'windKph': windKph,
      'forecast': forecast.map((f) => f.toMap()).toList(),
      'fetchedAt': fetchedAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }
}
