// QYENOS — Soil Presentation Screens: SoilProfileScreen
// Loop 133: Soil Profile screen displaying soil source badges, gauges, and fertilizer advice.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/soil/domain/services/fertilizer_rules_engine.dart';
import 'package:qyenos/features/soil/presentation/providers/soil_providers.dart';
import 'package:qyenos/features/soil/presentation/screens/manual_soil_entry_screen.dart';
import 'package:qyenos/features/soil/presentation/widgets/fertilizer_suggestion_card.dart';
import 'package:qyenos/features/soil/presentation/widgets/npk_gauge.dart';
import 'package:qyenos/features/soil/presentation/widgets/ph_gauge.dart';
import 'package:qyenos/features/soil/presentation/widgets/soil_source_badge.dart';

class SoilProfileScreen extends ConsumerWidget {
  const SoilProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final soilAsync = ref.watch(soilProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Soil Intelligence'),
      ),
      body: SafeArea(
        child: soilAsync.when(
          data: (soil) {
            final recs = FertilizerRulesEngine.generateRecommendations(soil);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(QySpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Soil Health Summary',
                        style: QyTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SoilSourceBadge(source: soil.source),
                    ],
                  ),
                  const SizedBox(height: QySpacing.lg),
                  PhGauge(phValue: soil.ph),
                  const SizedBox(height: QySpacing.lg),

                  Text(
                    'Primary Nutrients (NPK)',
                    style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: QySpacing.sm),
                  NpkGauge(label: 'Nitrogen (N)', valuePpm: soil.nitrogenPpm, idealMin: 40.0, idealMax: 80.0),
                  const SizedBox(height: QySpacing.xs),
                  NpkGauge(label: 'Phosphorus (P)', valuePpm: soil.phosphorusPpm, idealMin: 20.0, idealMax: 50.0),
                  const SizedBox(height: QySpacing.xs),
                  NpkGauge(label: 'Potassium (K)', valuePpm: soil.potassiumPpm, idealMin: 100.0, idealMax: 250.0),
                  const SizedBox(height: QySpacing.xl),

                  FertilizerSuggestionCard(recommendations: recs),
                  const SizedBox(height: QySpacing.xxl),

                  QyButton(
                    label: 'Update with Manual Lab Results',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const ManualSoilEntryScreen()),
                      );
                    },
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error loading soil data: $err')),
        ),
      ),
    );
  }
}
