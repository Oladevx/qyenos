// QYENOS — Profit Calculator Domain: ProfitCalculatorInput Entity
// Loop 226: Input model for standalone farmer "what-if" scenario exploration.

class ProfitCalculatorInput {
  const ProfitCalculatorInput({
    required this.cropId,
    required this.farmSizeHectares,
    this.customPricePerKg,
    this.customInputCostPerHectare,
    this.customTransportCost,
    this.customStorageDurationDays = 0,
  });

  final String cropId;
  final double farmSizeHectares;
  final double? customPricePerKg;
  final double? customInputCostPerHectare;
  final double? customTransportCost;
  final int customStorageDurationDays;

  bool get hasCustomOverrides =>
      customPricePerKg != null || customInputCostPerHectare != null;

  ProfitCalculatorInput copyWith({
    String? cropId,
    double? farmSizeHectares,
    double? customPricePerKg,
    double? customInputCostPerHectare,
    double? customTransportCost,
    int? customStorageDurationDays,
    bool clearPriceOverride = false,
    bool clearCostOverride = false,
  }) {
    return ProfitCalculatorInput(
      cropId: cropId ?? this.cropId,
      farmSizeHectares: farmSizeHectares ?? this.farmSizeHectares,
      customPricePerKg: clearPriceOverride ? null : (customPricePerKg ?? this.customPricePerKg),
      customInputCostPerHectare: clearCostOverride
          ? null
          : (customInputCostPerHectare ?? this.customInputCostPerHectare),
      customTransportCost: customTransportCost ?? this.customTransportCost,
      customStorageDurationDays:
          customStorageDurationDays ?? this.customStorageDurationDays,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cropId': cropId,
      'farmSizeHectares': farmSizeHectares,
      'customPricePerKg': customPricePerKg,
      'customInputCostPerHectare': customInputCostPerHectare,
      'customTransportCost': customTransportCost,
      'customStorageDurationDays': customStorageDurationDays,
    };
  }

  factory ProfitCalculatorInput.fromMap(Map<String, dynamic> map) {
    return ProfitCalculatorInput(
      cropId: map['cropId'] as String? ?? '',
      farmSizeHectares: (map['farmSizeHectares'] as num?)?.toDouble() ?? 1.0,
      customPricePerKg: (map['customPricePerKg'] as num?)?.toDouble(),
      customInputCostPerHectare:
          (map['customInputCostPerHectare'] as num?)?.toDouble(),
      customTransportCost: (map['customTransportCost'] as num?)?.toDouble(),
      customStorageDurationDays:
          (map['customStorageDurationDays'] as num?)?.toInt() ?? 0,
    );
  }
}
