// QYENOS — Profit Calculator Presentation: ProfitCalculatorScreen
// Loop 227: Main interactive screen for farmer profitability scenario exploration.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/services/analytics_service.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/crop_recommendation/presentation/providers/crop_recommendation_providers.dart';
import 'package:qyenos/features/crop_recommendation/presentation/widgets/roi_indicator.dart';
import 'package:qyenos/features/crop_recommendation/presentation/widgets/risk_score_visualization.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/profit_calculator_input.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/saved_profit_scenario.dart';
import 'package:qyenos/features/profit_calculator/domain/services/client_profitability_calculator.dart';
import 'package:qyenos/features/profit_calculator/presentation/providers/profit_calculator_providers.dart';
import 'package:qyenos/features/profit_calculator/presentation/widgets/comparison_to_estimate_indicator.dart';
import 'package:qyenos/features/profit_calculator/presentation/widgets/cost_breakdown_expander.dart';
import 'package:qyenos/features/profit_calculator/presentation/widgets/profit_calculator_form.dart';
import 'package:qyenos/features/profit_calculator/presentation/widgets/transport_cost_estimate_card.dart';

class ProfitCalculatorScreen extends ConsumerStatefulWidget {
  const ProfitCalculatorScreen({
    super.key,
    required this.farmId,
    this.initialCropId = 'maize',
    this.initialHectares = 2.0,
  });

  final String farmId;
  final String initialCropId;
  final double initialHectares;

  @override
  ConsumerState<ProfitCalculatorScreen> createState() => _ProfitCalculatorScreenState();
}

class _ProfitCalculatorScreenState extends ConsumerState<ProfitCalculatorScreen> {
  final AnalyticsService _analytics = AnalyticsService();
  final TextEditingController _labelController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _analytics.logEvent(AnalyticsEvent.profitCalculatorOpened);
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cropsAsync = ref.watch(allCropsProvider);
    final arg = (cropId: widget.initialCropId, hectares: widget.initialHectares);
    final calcState = ref.watch(profitCalculatorNotifierProvider(arg));
    final notifier = ref.read(profitCalculatorNotifierProvider(arg).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profit Calculator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            tooltip: 'My Saved Scenarios',
            onPressed: () {
              Navigator.of(context).pushNamed('/farms/${widget.farmId}/saved-scenarios');
            },
          ),
        ],
      ),
      body: cropsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading crops: $err')),
        data: (crops) {
          if (crops.isEmpty) {
            return const Center(child: Text('No crops available'));
          }

          final activeCrop = calcState.selectedCrop ??
              crops.firstWhere(
                (c) => c.id == calcState.input.cropId,
                orElse: () => crops.first,
              );

          // Calculate default platform estimate for comparison
          final defaultResult = ClientProfitabilityCalculator.calculate(
            crop: activeCrop,
            input: calcState.input.copyWith(clearPriceOverride: true, clearCostOverride: true),
          );

          final result = calcState.calculationResult ?? defaultResult;
          final costBreakdownAsync = ref.watch(costBreakdownProvider(activeCrop.id));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(QySpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Financial Snapshot
                _FinancialSnapshotCard(result: result),
                const SizedBox(height: QySpacing.lg),

                // Indicators Row
                Row(
                  children: [
                    Expanded(child: RoiIndicator(roi: result.roi)),
                    const SizedBox(width: QySpacing.md),
                    Expanded(child: RiskScoreVisualization(riskScore: result.riskScore)),
                  ],
                ),
                const SizedBox(height: QySpacing.lg),

                // Comparison to default estimate (if custom override exists)
                if (result.isCustomOverride) ...[
                  ComparisonToEstimateIndicator(
                    customRoi: result.roi,
                    defaultRoi: defaultResult.roi,
                    customProfit: result.netProfit,
                    defaultProfit: defaultResult.netProfit,
                  ),
                  const SizedBox(height: QySpacing.lg),
                ],

                // Form Controls
                ProfitCalculatorForm(
                  crops: crops,
                  selectedCrop: activeCrop,
                  input: calcState.input,
                  onCropChanged: (c) => notifier.setCrop(c),
                  onHectaresChanged: (h) => notifier.updateHectares(h),
                  onPriceOverrideChanged: (p) {
                    notifier.updateCustomPrice(p);
                    _analytics.logEvent(AnalyticsEvent.profitCalculatorOverrideUsed);
                  },
                  onCostOverrideChanged: (c) {
                    notifier.updateCustomInputCost(c);
                    _analytics.logEvent(AnalyticsEvent.profitCalculatorOverrideUsed);
                  },
                  onResetToDefaults: () => notifier.resetToDefaults(activeCrop),
                ),
                const SizedBox(height: QySpacing.lg),

                // Transport Cost Estimator (Loop 232)
                TransportCostEstimateCard(
                  distanceKm: 25.0, // Reference distance
                  quantityKg: activeCrop.typicalYieldPerHectare * calcState.input.farmSizeHectares,
                ),
                const SizedBox(height: QySpacing.lg),

                // Itemized Cost Breakdown (Loop 231)
                costBreakdownAsync.when(
                  data: (bd) => CostBreakdownExpander(
                    breakdown: bd,
                    farmSizeHectares: calcState.input.farmSizeHectares,
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: QySpacing.xxl),

                // Save Scenario CTA
                QyButton(
                  label: 'Save Scenario',
                  icon: Icons.bookmark_add_outlined,
                  onPressed: () => _showSaveDialog(context, activeCrop, result, calcState.input),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSaveDialog(
    BuildContext context,
    Crop crop,
    ClientProfitabilityResult result,

  ProfitCalculatorInput input,
  ) {
    _labelController.text = '${crop.name} Scenario (${input.farmSizeHectares} ha)';
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Save Profit Scenario'),
          content: TextField(
            controller: _labelController,
            decoration: const InputDecoration(
              labelText: 'Scenario Label',
              hintText: 'e.g. High Yield Maize Plan',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final scenario = SavedProfitScenario(
                  scenarioId: 'scen_${DateTime.now().millisecondsSinceEpoch}',
                  farmId: widget.farmId,
                  label: _labelController.text.trim(),
                  cropName: crop.name,
                  input: input,
                  computedRevenue: result.expectedRevenue,
                  computedCost: result.expectedCost,
                  computedRoi: result.roi,
                  computedRiskScore: result.riskScore,
                  savedAt: DateTime.now(),
                );

                await ref.read(profitCalculatorRepoProvider).saveScenario(scenario);
                ref.invalidate(savedScenariosProvider(widget.farmId));
                _analytics.logEvent(AnalyticsEvent.profitScenarioSaved);

                if (mounted) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Scenario saved successfully!')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}

class _FinancialSnapshotCard extends StatelessWidget {
  const _FinancialSnapshotCard({required this.result});

  final ClientProfitabilityResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QySpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [QyColors.primary900, QyColors.primary700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: QyRadius.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROJECTED NET PROFIT',
            style: QyTextStyles.labelMedium.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            '₦${result.netProfit.round()}',
            style: QyTextStyles.displayMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: QySpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _metric('Expected Revenue', '₦${result.expectedRevenue.round()}'),
              _metric('Expected Input Cost', '₦${result.expectedCost.round()}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: QyTextStyles.bodySmall.copyWith(color: Colors.white60)),
        Text(val, style: QyTextStyles.titleMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
