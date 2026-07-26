// QYENOS — Weather Domain Entities: WeatherAlert
// Loop 126: Weather alert data model schema (flood, drought, heat stress) with severity tiering.

enum WeatherAlertType {
  drought('Drought Risk', 'no_rain'),
  flood('Flood Warning', 'heavy_rain'),
  heatStress('Heat Stress Warning', 'high_temp'),
  frost('Frost Warning', 'low_temp');

  const WeatherAlertType(this.displayName, this.iconKey);
  final String displayName;
  final String iconKey;
}

enum WeatherAlertSeverity {
  low('Minor'),
  medium('Moderate'),
  high('High Risk');

  const WeatherAlertSeverity(this.displayName);
  final String displayName;
}

class WeatherAlert {
  const WeatherAlert({
    required this.alertId,
    required this.farmId,
    required this.alertType,
    required this.severity,
    required this.message,
    required this.recommendedAction,
    required this.triggeredAt,
    required this.expiresAt,
    this.acknowledged = false,
    this.aiEnhanced = false,
    this.reasoningSummary,
  });

  factory WeatherAlert.fromMap(Map<String, dynamic> map, String alertId) {
    return WeatherAlert(
      alertId: alertId,
      farmId: map['farmId'] as String? ?? '',
      alertType: WeatherAlertType.values.firstWhere(
        (e) => e.name == map['alertType'],
        orElse: () => WeatherAlertType.drought,
      ),
      severity: WeatherAlertSeverity.values.firstWhere(
        (e) => e.name == map['severity'],
        orElse: () => WeatherAlertSeverity.medium,
      ),
      message: map['message'] as String? ?? 'Weather anomaly detected.',
      recommendedAction: map['recommendedAction'] as String? ?? 'Inspect fields and monitor forecast.',
      triggeredAt: DateTime.tryParse(map['triggeredAt'] as String? ?? '') ?? DateTime.now(),
      expiresAt: DateTime.tryParse(map['expiresAt'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 3)),
      acknowledged: map['acknowledged'] as bool? ?? false,
      aiEnhanced: map['aiEnhanced'] as bool? ?? false,
      reasoningSummary: map['reasoningSummary'] as String?,
    );
  }

  final String alertId;
  final String farmId;
  final WeatherAlertType alertType;
  final WeatherAlertSeverity severity;
  final String message;
  final String recommendedAction;
  final DateTime triggeredAt;
  final DateTime expiresAt;
  final bool acknowledged;
  final bool aiEnhanced;
  final String? reasoningSummary;

  Map<String, dynamic> toMap() {
    return {
      'farmId': farmId,
      'alertType': alertType.name,
      'severity': severity.name,
      'message': message,
      'recommendedAction': recommendedAction,
      'triggeredAt': triggeredAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'acknowledged': acknowledged,
      'aiEnhanced': aiEnhanced,
      'reasoningSummary': reasoningSummary,
    };
  }
}
