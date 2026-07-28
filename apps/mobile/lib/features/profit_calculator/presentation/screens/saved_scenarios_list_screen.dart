// QYENOS — Profit Calculator Presentation: SavedScenariosListScreen
// Loop 235: List & comparison view of saved farmer profit scenarios.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/saved_profit_scenario.dart';
import 'package:qyenos/features/profit_calculator/presentation/providers/profit_calculator_providers.dart';

class SavedScenariosListScreen extends ConsumerWidget {
  const SavedScenariosListScreen({
    super.key,
    required this.farmId,
  });

  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scenariosAsync = ref.watch(savedScenariosProvider(farmId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Profit Scenarios'),
      ),
      body: scenariosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading scenarios: $err')),
        data: (scenarios) {
          if (scenarios.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bookmark_outline, size: 64, color: QyColors.neutral400),
                  const SizedBox(height: QySpacing.md),
                  Text('No Saved Scenarios', style: QyTextStyles.headlineSmall),
                  const SizedBox(height: QySpacing.xs),
                  Text(
                    'Explore profitability in the calculator and tap "Save Scenario".',
                    style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(QySpacing.lg),
            itemCount: scenarios.length,
            separatorBuilder: (_, __) => const SizedBox(height: QySpacing.md),
            itemBuilder: (ctx, i) {
              final sc = scenarios[i];
              return _SavedScenarioCard(scenario: sc, farmId: farmId);
            },
          );
        },
      ),
    );
  }
}

class _SavedScenarioCard extends ConsumerWidget {
  const _SavedScenarioCard({
    required this.scenario,
    required this.farmId,
  });

  final SavedProfitScenario scenario;
  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: QyRadius.mdAll,
        side: BorderSide(color: QyColors.neutral200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(QySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    scenario.label,
                    style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: QyColors.error, size: 20),
                  onPressed: () async {
                    await ref
                        .read(profitCalculatorRepoProvider)
                        .deleteScenario(farmId, scenario.scenarioId);
                    ref.invalidate(savedScenariosProvider(farmId));
                  },
                ),
              ],
            ),
            Text(
              '${scenario.cropName} • ${scenario.input.farmSizeHectares} Hectares',
              style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral700),
            ),
            const SizedBox(height: QySpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _stat('Projected Profit', '₦${scenario.netProfit.round()}'),
                _stat('ROI', '${scenario.computedRoi.toStringAsFixed(1)}%'),
                _stat('Risk', '${scenario.computedRiskScore.toStringAsFixed(1)} / 10'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600)),
        Text(val, style: QyTextStyles.labelLarge.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
