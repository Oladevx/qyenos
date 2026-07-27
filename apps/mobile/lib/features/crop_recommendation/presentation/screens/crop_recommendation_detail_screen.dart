// QYENOS — Crop Recommendation Detail Screen: Single Crop Rationale & Feedback
// Loops 156, 168, 169: Full rationale, RiskScoreVisualization gauge, financial breakdown,
// and farmer feedback (planted / outcome).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_card.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';

class CropRecommendationDetailScreen extends StatefulWidget {
  const CropRecommendationDetailScreen({
    super.key,
    required this.cropId,
    this.generation,
  });

  final String cropId;
  final CropRecommendationGeneration? generation;

  @override
  State<CropRecommendationDetailScreen> createState() =>
      _CropRecommendationDetailScreenState();
}

class _CropRecommendationDetailScreenState
    extends State<CropRecommendationDetailScreen> {
  bool? _planted;
  String? _outcome;

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      debugPrint(
        '📊 Analytics: crop_recommendation_detail_viewed cropId=${widget.cropId}',
      );
    }
  }

  CropRecommendationResult _resolveResult() {
    if (widget.generation != null) {
      final match = widget.generation!.results
          .where((r) => r.cropId == widget.cropId);
      if (match.isNotEmpty) return match.first;
    }
    return CropRecommendationResult(
      cropId: widget.cropId,
      cropName: widget.cropId.isEmpty ? 'Maize' : widget.cropId,
      imageUrl: '',
      expectedRevenue: 450000.0,
      expectedCost: 85000.0,
      roi: 429.4,
      riskScore: 3.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _resolveResult();

    return Scaffold(
      appBar: AppBar(title: Text(result.cropName)),
      body: ListView(
        padding: const EdgeInsets.all(QySpacing.md),
        children: [
          // Crop Header
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: QyColors.primary900.withValues(alpha: 0.1),
                child: Text(
                  result.cropName.isNotEmpty ? result.cropName[0] : 'C',
                  style: QyTextStyles.headlineMedium,
                ),
              ),
              const SizedBox(width: QySpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result.cropName, style: QyTextStyles.headlineMedium),
                    Text(
                      'Season: ${widget.generation?.season ?? "2026 Wet Season"}',
                      style: QyTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: QySpacing.lg),

          // Loop 168: Risk Score Visualization
          RiskScoreVisualization(riskScore: result.riskScore),
          const SizedBox(height: QySpacing.lg),

          // Financial Breakdown
          CropDetailFinancialBreakdown(result: result),
          const SizedBox(height: QySpacing.lg),

          // Soil & Weather Context Cards
          const CropDetailContextCard(),
          const SizedBox(height: QySpacing.lg),

          // Full Rationale / Fallback explanation
          Text('Why This Recommendation', style: QyTextStyles.titleLarge),
          const SizedBox(height: QySpacing.xs),
          QyCard(
            child: Text(
              result.rationale ??
                  'Ranked by estimated ROI based on current soil and weather data.',
              style: QyTextStyles.bodyMedium,
            ),
          ),
          const SizedBox(height: QySpacing.lg),

          // Loop 169: Planted & Outcome Feedback
          Text('Your Feedback', style: QyTextStyles.titleLarge),
          const SizedBox(height: QySpacing.xs),
          QyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Did you plant this crop?', style: QyTextStyles.labelLarge),
                const SizedBox(height: QySpacing.xs),
                Wrap(
                  spacing: QySpacing.xs,
                  children: [
                    ChoiceChip(
                      label: const Text('Yes'),
                      selected: _planted == true,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _planted = true);
                          if (kDebugMode) {
                            debugPrint(
                              '📊 Analytics: crop_recommendation_feedback_planted planted=true',
                            );
                          }
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('No'),
                      selected: _planted == false,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _planted = false;
                            _outcome = null;
                          });
                          if (kDebugMode) {
                            debugPrint(
                              '📊 Analytics: crop_recommendation_feedback_planted planted=false',
                            );
                          }
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Not yet'),
                      selected: _planted == null,
                      onSelected: (_) => setState(() {
                        _planted = null;
                        _outcome = null;
                      }),
                    ),
                  ],
                ),

                // Outcome feedback — only visible if planted: true
                if (_planted == true) ...[
                  const Divider(height: QySpacing.lg),
                  Text('How did it go?', style: QyTextStyles.labelLarge),
                  const SizedBox(height: QySpacing.xs),
                  Wrap(
                    spacing: QySpacing.xs,
                    children: [
                      ChoiceChip(
                        label: const Text('Much Better'),
                        selected: _outcome == 'much_better',
                        onSelected: (_) {
                          setState(() => _outcome = 'much_better');
                          if (kDebugMode) {
                            debugPrint(
                              '📊 Analytics: crop_recommendation_feedback_outcome outcome=much_better',
                            );
                          }
                        },
                      ),
                      ChoiceChip(
                        label: const Text('As Expected'),
                        selected: _outcome == 'as_expected',
                        onSelected: (_) {
                          setState(() => _outcome = 'as_expected');
                          if (kDebugMode) {
                            debugPrint(
                              '📊 Analytics: crop_recommendation_feedback_outcome outcome=as_expected',
                            );
                          }
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Worse'),
                        selected: _outcome == 'worse',
                        onSelected: (_) {
                          setState(() => _outcome = 'worse');
                          if (kDebugMode) {
                            debugPrint(
                              '📊 Analytics: crop_recommendation_feedback_outcome outcome=worse',
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: QySpacing.xl),
        ],
      ),
    );
  }
}

// ── Risk Score Gauge Widget (Loop 168) ──────────────────────────

class RiskScoreVisualization extends StatelessWidget {
  const RiskScoreVisualization({super.key, required this.riskScore});

  final double riskScore;

  @override
  Widget build(BuildContext context) {
    final isLow = riskScore <= 3;
    final isMedium = riskScore > 3 && riskScore <= 6;
    final color = isLow ? Colors.green : isMedium ? Colors.orange : Colors.red;
    final label = isLow ? 'Low Risk' : isMedium ? 'Medium Risk' : 'High Risk';

    return QyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Risk Score', style: QyTextStyles.titleLarge),
              Text(
                '$label (${riskScore.toStringAsFixed(1)}/10)',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: QySpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (riskScore / 10).clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            isLow
                ? 'Excellent match for regional soil pH and climate.'
                : isMedium
                    ? 'Moderate risk due to rainfall timing variability.'
                    : 'Higher risk due to soil pH or water availability mismatch.',
            style: QyTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}

// ── Financial Breakdown Table ───────────────────────────────────

class CropDetailFinancialBreakdown extends StatelessWidget {
  const CropDetailFinancialBreakdown({super.key, required this.result});

  final CropRecommendationResult result;

  @override
  Widget build(BuildContext context) {
    return QyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Financial Projection (per Ha)', style: QyTextStyles.titleLarge),
          const SizedBox(height: QySpacing.sm),
          _buildRow(
            'Expected Revenue',
            '₦${result.expectedRevenue.toStringAsFixed(0)}',
          ),
          const Divider(),
          _buildRow(
            'Input Cost',
            '₦${result.expectedCost.toStringAsFixed(0)}',
          ),
          const Divider(),
          _buildRow(
            'Net Profit',
            '₦${(result.expectedRevenue - result.expectedCost).toStringAsFixed(0)}',
          ),
          const Divider(),
          _buildRow(
            'Expected ROI',
            '+${result.roi.toStringAsFixed(1)}%',
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: QyTextStyles.bodyMedium),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? QyColors.primary900 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Context Cards (Soil / Weather Snippets) ─────────────────────

class CropDetailContextCard extends StatelessWidget {
  const CropDetailContextCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: QyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.grass, color: QyColors.primary900, size: 18),
                    SizedBox(width: 4),
                    Text(
                      'Soil Fit',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('pH 6.5 (Loamy)', style: QyTextStyles.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(width: QySpacing.sm),
        Expanded(
          child: QyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.wb_sunny, color: Colors.orange, size: 18),
                    SizedBox(width: 4),
                    Text(
                      'Weather Fit',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Partly Cloudy, 65% Hum', style: QyTextStyles.bodyMedium),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
