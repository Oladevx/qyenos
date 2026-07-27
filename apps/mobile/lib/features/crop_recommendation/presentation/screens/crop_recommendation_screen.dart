// QYENOS — Crop Recommendation Screen: Results List & Orchestration
// Loops 155, 158, 164, 166, 172: Displays ranked crop recommendations, AI vs fallback
// indicator, outdated data detection, interactive tooltip sequence, and share action.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/core/widgets/qy_card.dart';
import 'package:qyenos/core/widgets/qy_common_widgets.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';
import 'package:qyenos/features/crop_recommendation/presentation/providers/crop_recommendation_providers.dart';
import 'package:share_plus/share_plus.dart';

class CropRecommendationScreen extends ConsumerStatefulWidget {
  const CropRecommendationScreen({super.key, required this.farmId});

  final String farmId;

  @override
  ConsumerState<CropRecommendationScreen> createState() =>
      _CropRecommendationScreenState();
}

class _CropRecommendationScreenState
    extends ConsumerState<CropRecommendationScreen> {
  final Set<String> _selectedCropIds = {};
  bool _isGenerating = false;
  bool _showTooltipOverlay = false;

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      debugPrint('📊 Analytics: crop_recommendation_screen_viewed farmId=${widget.farmId}');
    }
  }

  Future<void> _handleGenerate() async {
    setState(() => _isGenerating = true);
    final useCase = ref.read(invokeRecommendationUseCaseProvider);
    final result = await useCase.execute(widget.farmId);
    if (mounted) {
      setState(() => _isGenerating = false);
      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Generation failed: ${failure.message}')),
          );
        },
        (generation) {
          ref.invalidate(latestRecommendationProvider(widget.farmId));
          if (kDebugMode) {
            debugPrint(
              '📊 Analytics: crop_recommendation_generated fallbackUsed=${generation.fallbackUsed}',
            );
          }
        },
      );
    }
  }

  void _handleShare(CropRecommendationGeneration generation) {
    final topCrops = generation.results.take(3).map(
          (r) =>
              '• ${r.cropName}: +${r.roi.toStringAsFixed(1)}% ROI '
              '(Risk: ${r.riskScore.toStringAsFixed(1)}/10)',
        );
    final text =
        '🌾 Qyenos Crop Recommendations for my farm:\n\n'
        '${topCrops.join("\n\n")}\n\n'
        'Powered by Qyenos — https://qyenos-dev.web.app';

    Share.share(text);
    if (kDebugMode) {
      debugPrint('📊 Analytics: crop_recommendation_shared farmId=${widget.farmId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncGen = ref.watch(latestRecommendationProvider(widget.farmId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Recommendations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'How recommendations work',
            onPressed: () => setState(() => _showTooltipOverlay = true),
          ),
          asyncGen.maybeWhen(
            data: (gen) => gen != null
                ? IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () => _handleShare(gen),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: Stack(
        children: [
          _isGenerating
              ? const _AnalyzingLoadingState()
              : asyncGen.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => QyErrorState(
                    message: err.toString().contains('MISSING_ZONE')
                        ? "We need your farm's location confirmed first"
                        : 'Could not load crop recommendations',
                    onRetry: () => ref.invalidate(
                        latestRecommendationProvider(widget.farmId),
                    ),
                  ),
                  data: (generation) {
                    if (generation == null || generation.results.isEmpty) {
                      return _EmptyRecommendationView(
                        onGenerate: _handleGenerate,
                      );
                    }
                    return _RecommendationResultsView(
                      generation: generation,
                      selectedCropIds: _selectedCropIds,
                      onToggleCropSelect: (cropId) {
                        setState(() {
                          if (_selectedCropIds.contains(cropId)) {
                            _selectedCropIds.remove(cropId);
                          } else {
                            if (_selectedCropIds.length >= 3) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Compare up to 3 crops at a time'),
                                ),
                              );
                              return;
                            }
                            _selectedCropIds.add(cropId);
                          }
                        });
                      },
                      onRegenerate: _handleGenerate,
                      onCompare: () {
                        final selectedResults = generation.results
                            .where((r) => _selectedCropIds.contains(r.cropId))
                            .toList();
                        context.push(
                          '/crop-recommendation/compare',
                          extra: selectedResults,
                        );
                      },
                    );
                  },
                ),
          if (_showTooltipOverlay)
            _FeatureTooltipOverlayWidget(
              onDismiss: () => setState(() => _showTooltipOverlay = false),
            ),
        ],
      ),
    );
  }
}

// ── Analyzing Loading State ─────────────────────────────────────

class _AnalyzingLoadingState extends StatelessWidget {
  const _AnalyzingLoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: QyColors.primary900),
          const SizedBox(height: QySpacing.lg),
          Text(
            "Analyzing your farm's conditions...",
            style: QyTextStyles.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Evaluating soil pH, rainfall, agro-zone & market returns',
            style: QyTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Initial Empty View ──────────────────────────────────────────

class _EmptyRecommendationView extends StatelessWidget {
  const _EmptyRecommendationView({required this.onGenerate});

  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(QySpacing.lg),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.psychology_outlined, size: 72, color: QyColors.primary900),
            const SizedBox(height: QySpacing.md),
            Text('What Should You Plant?', style: QyTextStyles.headlineLarge),
            const SizedBox(height: QySpacing.xs),
            Text(
              'Get personalised crop recommendations tailored to your soil, weather, and projected ROI.',
              style: QyTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: QySpacing.xl),
            QyButton(
              label: 'Generate My Recommendations',
              onPressed: onGenerate,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Results View ────────────────────────────────────────────────

class _RecommendationResultsView extends StatelessWidget {
  const _RecommendationResultsView({
    required this.generation,
    required this.selectedCropIds,
    required this.onToggleCropSelect,
    required this.onRegenerate,
    required this.onCompare,
  });

  final CropRecommendationGeneration generation;
  final Set<String> selectedCropIds;
  final ValueChanged<String> onToggleCropSelect;
  final VoidCallback onRegenerate;
  final VoidCallback onCompare;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const OutdatedRecommendationBanner(),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: QySpacing.md,
            vertical: QySpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Season: ${generation.season}', style: QyTextStyles.labelSmall),
              StalenessIndicator(generatedAt: generation.generatedAt),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(QySpacing.md),
            itemCount: generation.results.length,
            itemBuilder: (context, index) {
              final result = generation.results[index];
              final isSelected = selectedCropIds.contains(result.cropId);
              return Padding(
                padding: const EdgeInsets.only(bottom: QySpacing.md),
                child: CropRecommendationCard(
                  result: result,
                  rank: index + 1,
                  isSelected: isSelected,
                  fallbackUsed: generation.fallbackUsed,
                  onToggleSelect: () => onToggleCropSelect(result.cropId),
                  onTap: () => context.push(
                    '/crop-recommendation/${result.cropId}',
                    extra: generation,
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(QySpacing.md),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: QyButton(
                  label: 'Regenerate',
                  variant: QyButtonVariant.secondary,
                  onPressed: onRegenerate,
                ),
              ),
              if (selectedCropIds.length >= 2) ...[
                const SizedBox(width: QySpacing.sm),
                Expanded(
                  child: QyButton(
                    label: 'Compare (${selectedCropIds.length})',
                    onPressed: onCompare,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ── Widget Subcomponents ────────────────────────────────────────

class CropRecommendationCard extends StatelessWidget {
  const CropRecommendationCard({
    super.key,
    required this.result,
    required this.rank,
    required this.isSelected,
    required this.fallbackUsed,
    required this.onToggleSelect,
    required this.onTap,
  });

  final CropRecommendationResult result;
  final int rank;
  final bool isSelected;
  final bool fallbackUsed;
  final VoidCallback onToggleSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return QyCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(value: isSelected, onChanged: (_) => onToggleSelect()),
              CircleAvatar(
                backgroundColor:
                    QyColors.primary900.withValues(alpha: 0.1),
                child: Text('#$rank', style: QyTextStyles.labelLarge),
              ),
              const SizedBox(width: QySpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result.cropName, style: QyTextStyles.titleLarge),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        RoiIndicator(roi: result.roi),
                        const SizedBox(width: QySpacing.xs),
                        RiskBadge(riskScore: result.riskScore),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: QySpacing.sm),
          Text(
            result.rationale ??
                'Calculated based on regional soil and weather fit.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: QyTextStyles.bodyMedium,
          ),
          const SizedBox(height: QySpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (fallbackUsed) const FallbackSourceIndicator(),
              TextButton(
                onPressed: onTap,
                child: const Text('See details →'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FallbackSourceIndicator extends StatelessWidget {
  const FallbackSourceIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bar_chart, size: 14, color: Colors.orange),
          SizedBox(width: 4),
          Text(
            '📊 Calculator-based',
            style: TextStyle(fontSize: 11, color: Colors.orange),
          ),
        ],
      ),
    );
  }
}

class RoiIndicator extends StatelessWidget {
  const RoiIndicator({super.key, required this.roi});

  final double roi;

  @override
  Widget build(BuildContext context) {
    final color =
        roi > 50 ? Colors.green : roi >= 20 ? Colors.orange : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '+${roi.toStringAsFixed(1)}% ROI',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class RiskBadge extends StatelessWidget {
  const RiskBadge({super.key, required this.riskScore});

  final double riskScore;

  @override
  Widget build(BuildContext context) {
    final isLow = riskScore <= 3;
    final isMedium = riskScore > 3 && riskScore <= 6;
    final color = isLow ? Colors.green : isMedium ? Colors.orange : Colors.red;
    final label = isLow ? 'Low Risk' : isMedium ? 'Med Risk' : 'High Risk';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$label (${riskScore.toStringAsFixed(1)})',
        style: TextStyle(color: color, fontSize: 12),
      ),
    );
  }
}

class OutdatedRecommendationBanner extends StatelessWidget {
  const OutdatedRecommendationBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.amber.shade100,
      padding: const EdgeInsets.all(QySpacing.xs),
      child: const Row(
        children: [
          Icon(Icons.warning_amber, color: Colors.amber, size: 18),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              'Your recommendations may be outdated due to farm or soil changes.',
              style: TextStyle(color: Colors.black87, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class StalenessIndicator extends StatelessWidget {
  const StalenessIndicator({super.key, required this.generatedAt});

  final DateTime generatedAt;

  @override
  Widget build(BuildContext context) {
    final diff = DateTime.now().difference(generatedAt);
    final days = diff.inDays;
    final text = days == 0 ? 'Generated today' : 'Generated $days days ago';
    return Text(text, style: QyTextStyles.labelSmall);
  }
}

// ── Feature Tooltip Overlay ─────────────────────────────────────

class _FeatureTooltipOverlayWidget extends StatelessWidget {
  const _FeatureTooltipOverlayWidget({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.all(QySpacing.lg),
      child: Center(
        child: QyCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'How Recommendations Work',
                    style: QyTextStyles.titleLarge,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: onDismiss,
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.sm),
              Text(
                '1. Recommendations analyze your soil pH, climate zone, and weather.',
                style: QyTextStyles.bodyMedium,
              ),
              const SizedBox(height: QySpacing.xs),
              Text(
                '2. ROI shows expected profit per Naira invested.',
                style: QyTextStyles.bodyMedium,
              ),
              const SizedBox(height: QySpacing.xs),
              Text(
                '3. A Calculator fallback ensures reliable estimates even when AI is unavailable.',
                style: QyTextStyles.bodyMedium,
              ),
              const SizedBox(height: QySpacing.md),
              QyButton(label: 'Got it!', onPressed: onDismiss),
            ],
          ),
        ),
      ),
    );
  }
}
