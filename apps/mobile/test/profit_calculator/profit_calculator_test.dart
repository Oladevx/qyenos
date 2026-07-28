// QYENOS — Profit Calculator Module Test Suite (Loop 240)
// Cross-language mathematical consistency test, custom override calculation, and cost breakdown fallback.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/profit_calculator_input.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/cost_breakdown.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/saved_profit_scenario.dart';
import 'package:qyenos/features/profit_calculator/domain/services/client_profitability_calculator.dart';

void main() {
  group('PROFIT CALCULATOR TEST SUITE', () {
    final testCrop = Crop(
      id: 'maize',
      name: 'Maize',
      category: 'Staple',
      imageUrl: '',
      description: 'Test Maize',
      commonNames: const {},
      typicalYieldPerHectare: 2500.0,
      typicalInputCostPerHectare: 85000.0,
      waterRequirement: WaterRequirement.medium,
      soilPhMin: 5.5,
      soilPhMax: 7.5,
    );

    test('Cross-Language Consistency: Dart calculator matches TS baseline outputs', () {
      const input = ProfitCalculatorInput(
        cropId: 'maize',
        farmSizeHectares: 2.0,
      );

      final result = ClientProfitabilityCalculator.calculate(
        crop: testCrop,
        input: input,
        soilPh: 6.5,
        waterAvailability: 'medium',
      );

      // Expected math (matching TS calculation):
      // totalYield = 2500 * 2.0 = 5000 kg
      // effectivePrice = 180 NGN/kg (from reference map)
      // expectedRevenue = 5000 * 180 = 900,000 NGN
      // expectedCost = 85,000 * 2.0 = 170,000 NGN
      // netProfit = 900,000 - 170,000 = 730,000 NGN
      // ROI = (730,000 / 170,000) * 100 = 429.4%

      expect(result.expectedRevenue, equals(900000.0));
      expect(result.expectedCost, equals(170000.0));
      expect(result.netProfit, equals(730000.0));
      expect(result.roi, equals(429.4));
      expect(result.insufficientData, isFalse);
    });

    test('Custom Overrides: Price and cost overrides correctly update financial estimates', () {
      const customInput = ProfitCalculatorInput(
        cropId: 'maize',
        farmSizeHectares: 2.0,
        customPricePerKg: 250.0, // Override 180 -> 250
        customInputCostPerHectare: 100000.0, // Override 85k -> 100k
      );

      final result = ClientProfitabilityCalculator.calculate(
        crop: testCrop,
        input: customInput,
      );

      expect(result.expectedRevenue, equals(5000 * 250.0)); // 1,250,000 NGN
      expect(result.expectedCost, equals(100000.0 * 2.0)); // 200,000 NGN
      expect(result.netProfit, equals(1050000.0));
      expect(result.isCustomOverride, isTrue);
    });

    test('Cost Breakdown & Graceful Fallback', () {
      const bd = CostBreakdown(
        cropId: 'maize',
        seedCostPerHectare: 25000.0,
        fertilizerCostPerHectare: 40000.0,
        laborCostPerHectare: 20000.0,
        otherCostPerHectare: 0.0,
        source: 'Test Source',
      );

      expect(bd.totalItemizedCost, equals(85000.0));

      // Serialization roundtrip
      final map = bd.toMap();
      final restored = CostBreakdown.fromMap(map, bd.cropId);
      expect(restored.totalItemizedCost, equals(85000.0));
      expect(restored.source, equals('Test Source'));
    });

    test('Saved Scenario Snapshot Persistence', () {
      const input = ProfitCalculatorInput(
        cropId: 'maize',
        farmSizeHectares: 3.0,
        customPricePerKg: 300.0,
      );

      final scenario = SavedProfitScenario(
        scenarioId: 'scen_001',
        farmId: 'farm_001',
        label: 'High Yield Plan',
        cropName: 'Maize',
        input: input,
        computedRevenue: 2250000.0,
        computedCost: 255000.0,
        computedRoi: 782.4,
        computedRiskScore: 4.0,
        savedAt: DateTime(2026, 8, 1),
      );

      expect(scenario.netProfit, equals(1995000.0));

      // Serialization roundtrip
      final map = scenario.toMap();
      final restored = SavedProfitScenario.fromMap(map, scenario.scenarioId, scenario.farmId);
      expect(restored.label, equals('High Yield Plan'));
      expect(restored.computedRoi, equals(782.4));
      expect(restored.input.customPricePerKg, equals(300.0));
    });
  });
}
