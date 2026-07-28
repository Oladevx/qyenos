// QYENOS — Profit Calculator Domain: SavedProfitScenario Entity
// Loop 235: Persisted snapshot entity for farmer saved scenarios.

import 'package:qyenos/features/profit_calculator/domain/entities/profit_calculator_input.dart';

class SavedProfitScenario {
  const SavedProfitScenario({
    required this.scenarioId,
    required this.farmId,
    required this.label,
    required this.cropName,
    required this.input,
    required this.computedRevenue,
    required this.computedCost,
    required this.computedRoi,
    required this.computedRiskScore,
    required this.savedAt,
  });

  final String scenarioId;
  final String farmId;
  final String label;
  final String cropName;
  final ProfitCalculatorInput input;
  final double computedRevenue;
  final double computedCost;
  final double computedRoi;
  final double computedRiskScore;
  final DateTime savedAt;

  double get netProfit => computedRevenue - computedCost;

  Map<String, dynamic> toMap() {
    return {
      'farmId': farmId,
      'label': label,
      'cropName': cropName,
      'input': input.toMap(),
      'computedResult': {
        'expectedRevenue': computedRevenue,
        'expectedCost': computedCost,
        'roi': computedRoi,
        'riskScore': computedRiskScore,
      },
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory SavedProfitScenario.fromMap(
      Map<String, dynamic> map, String scenarioId, String farmId) {
    final inputMap = (map['input'] as Map<String, dynamic>?) ?? {};
    final result = (map['computedResult'] as Map<String, dynamic>?) ?? {};

    return SavedProfitScenario(
      scenarioId: scenarioId,
      farmId: farmId,
      label: map['label'] as String? ?? 'Saved Scenario',
      cropName: map['cropName'] as String? ?? 'Maize',
      input: ProfitCalculatorInput.fromMap(inputMap),
      computedRevenue: (result['expectedRevenue'] as num?)?.toDouble() ?? 0.0,
      computedCost: (result['expectedCost'] as num?)?.toDouble() ?? 0.0,
      computedRoi: (result['expectedRoi'] as num?)?.toDouble() ??
          (result['roi'] as num?)?.toDouble() ??
          0.0,
      computedRiskScore: (result['riskScore'] as num?)?.toDouble() ?? 5.0,
      savedAt: DateTime.tryParse(map['savedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
