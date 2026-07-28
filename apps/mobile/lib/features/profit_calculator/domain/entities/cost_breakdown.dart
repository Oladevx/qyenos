// QYENOS — Profit Calculator Domain: CostBreakdown Entity
// Loop 231: Itemized reference cost library entity (seed, fertilizer, labor, other).

class CostBreakdown {
  const CostBreakdown({
    required this.cropId,
    required this.seedCostPerHectare,
    required this.fertilizerCostPerHectare,
    required this.laborCostPerHectare,
    required this.otherCostPerHectare,
    required this.source,
  });

  final String cropId;
  final double seedCostPerHectare;
  final double fertilizerCostPerHectare;
  final double laborCostPerHectare;
  final double otherCostPerHectare;
  final String source;

  double get totalItemizedCost =>
      seedCostPerHectare +
      fertilizerCostPerHectare +
      laborCostPerHectare +
      otherCostPerHectare;

  Map<String, dynamic> toMap() {
    return {
      'seedCostPerHectare': seedCostPerHectare,
      'fertilizerCostPerHectare': fertilizerCostPerHectare,
      'laborCostPerHectare': laborCostPerHectare,
      'otherCostPerHectare': otherCostPerHectare,
      'source': source,
    };
  }

  factory CostBreakdown.fromMap(Map<String, dynamic> map, String cropId) {
    return CostBreakdown(
      cropId: cropId,
      seedCostPerHectare: (map['seedCostPerHectare'] as num?)?.toDouble() ?? 0.0,
      fertilizerCostPerHectare:
          (map['fertilizerCostPerHectare'] as num?)?.toDouble() ?? 0.0,
      laborCostPerHectare:
          (map['laborCostPerHectare'] as num?)?.toDouble() ?? 0.0,
      otherCostPerHectare:
          (map['otherCostPerHectare'] as num?)?.toDouble() ?? 0.0,
      source: map['source'] as String? ?? 'National Agro Data',
    );
  }
}
