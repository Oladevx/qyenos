// QYENOS — Profit Calculator Service: ClientProfitabilityCalculator
// Loop 226: Dart client-side port of Loop 148's deterministic calculation engine.
// Guarantees cross-language mathematical consistency with the TS server implementation.

import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/profit_calculator_input.dart';

class ClientProfitabilityResult {
  const ClientProfitabilityResult({
    required this.cropId,
    required this.cropName,
    required this.expectedRevenue,
    required this.expectedCost,
    required this.netProfit,
    required this.roi,
    required this.riskScore,
    required this.breakdown,
    required this.insufficientData,
    this.insufficientDataReason,
    this.isCustomOverride = false,
  });

  final String cropId;
  final String cropName;
  final double expectedRevenue;
  final double expectedCost;
  final double netProfit;
  final double roi;
  final double riskScore;
  final List<Map<String, dynamic>> breakdown;
  final bool insufficientData;
  final String? insufficientDataReason;
  final bool isCustomOverride;
}

const Map<String, double> kStaticReferencePricesNgnPerKg = {
  'maize': 180.0,
  'rice': 380.0,
  'cassava': 85.0,
  'yam': 250.0,
  'sorghum': 160.0,
  'groundnut': 450.0,
  'cowpea': 520.0,
  'tomato': 220.0,
};

class ClientProfitabilityCalculator {
  static ClientProfitabilityResult calculate({
    required Crop crop,
    required ProfitCalculatorInput input,
    double soilPh = 6.5,
    String waterAvailability = 'medium',
  }) {
    if (crop.typicalYieldPerHectare <= 0 || crop.typicalInputCostPerHectare <= 0) {
      return ClientProfitabilityResult(
        cropId: crop.id,
        cropName: crop.name,
        expectedRevenue: 0,
        expectedCost: 0,
        netProfit: 0,
        roi: 0,
        riskScore: 9,
        breakdown: const [],
        insufficientData: true,
        insufficientDataReason: 'Insufficient reference yield or cost data for calculation',
      );
    }

    final effectivePricePerKg = input.customPricePerKg ??
        kStaticReferencePricesNgnPerKg[crop.id.toLowerCase()] ??
        200.0;

    final effectiveCostPerHectare =
        input.customInputCostPerHectare ?? crop.typicalInputCostPerHectare;

    final totalYieldKg = crop.typicalYieldPerHectare * input.farmSizeHectares;
    final expectedRevenue = totalYieldKg * effectivePricePerKg;

    // Transport & Storage costs
    final transportCost = input.customTransportCost ?? 0.0;
    final storageCost = (input.customStorageDurationDays * 0.5) * totalYieldKg; // 0.5 NGN/kg/day

    final expectedCost = (effectiveCostPerHectare * input.farmSizeHectares) +
        transportCost +
        storageCost;

    final netProfit = expectedRevenue - expectedCost;
    final roi = expectedCost > 0 ? (netProfit / expectedCost) * 100.0 : 0.0;

    // Risk Score Heuristic (1–10 scale)
    double riskScore = 5.0;
    if (crop.waterRequirement == 'high' && waterAvailability == 'low') {
      riskScore += 3;
    } else if (crop.waterRequirement == 'high' && waterAvailability == 'medium') {
      riskScore += 1;
    } else if (crop.waterRequirement == 'low' && waterAvailability == 'low') {
      riskScore -= 1;
    }

    if (soilPh < crop.soilPhMin || soilPh > crop.soilPhMax) {
      riskScore += 2;
    } else {
      riskScore -= 1;
    }

    riskScore = riskScore.clamp(1.0, 10.0);

    final breakdown = [
      {'label': 'Estimated Produce Yield (kg)', 'amount': totalYieldKg.round()},
      {'label': 'Market Reference Price (NGN/kg)', 'amount': effectivePricePerKg},
      {'label': 'Total Expected Revenue (NGN)', 'amount': expectedRevenue.round()},
      {'label': 'Total Operating Input Cost (NGN)', 'amount': expectedCost.round()},
      if (transportCost > 0) {'label': 'Estimated Transport Cost (NGN)', 'amount': transportCost.round()},
      if (storageCost > 0) {'label': 'Estimated Storage Cost (NGN)', 'amount': storageCost.round()},
      {'label': 'Net Projected Profit (NGN)', 'amount': netProfit.round()},
    ];

    return ClientProfitabilityResult(
      cropId: crop.id,
      cropName: crop.name,
      expectedRevenue: expectedRevenue.roundToDouble(),
      expectedCost: expectedCost.roundToDouble(),
      netProfit: netProfit.roundToDouble(),
      roi: (roi * 10).round() / 10.0,
      riskScore: riskScore,
      breakdown: breakdown,
      insufficientData: false,
      isCustomOverride: input.hasCustomOverrides,
    );
  }
}
