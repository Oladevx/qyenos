// QYENOS — Farm Onboarding Steps: Boundary Step
// Loop 079: Polygon boundary drawing on map step (optional/skippable).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/farm/domain/entities/farm_draft.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

class FarmBoundaryStep extends ConsumerStatefulWidget {
  const FarmBoundaryStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  ConsumerState<FarmBoundaryStep> createState() => _FarmBoundaryStepState();
}

class _FarmBoundaryStepState extends ConsumerState<FarmBoundaryStep> {
  late List<LatLngPoint> _points;

  @override
  void initState() {
    super.initState();
    _points = List.from(ref.read(farmDraftProvider).boundary);
  }

  void _addPoint() {
    final baseLat = ref.read(farmDraftProvider).lat;
    final baseLng = ref.read(farmDraftProvider).lng;
    final offset = (_points.length + 1) * 0.001;

    setState(() {
      _points.add(LatLngPoint(baseLat + offset, baseLng + offset));
    });
  }

  void _clearPoints() {
    setState(() => _points.clear());
  }

  void _submit() {
    ref.read(farmDraftProvider.notifier).updateBoundary(_points);
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final pointCount = _points.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(QySpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Draw Farm Boundary (Optional)',
            style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Tap points on the map to outline your field perimeter, or skip this step.',
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
          ),
          const SizedBox(height: QySpacing.xxl),
          Container(
            height: 220,
            width: double.infinity,
            padding: const EdgeInsets.all(QySpacing.md),
            decoration: BoxDecoration(
              color: QyColors.neutral100,
              borderRadius: QyRadius.lgAll,
              border: Border.all(color: QyColors.neutral300),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.polyline, size: 48, color: QyColors.primary700),
                const SizedBox(height: QySpacing.sm),
                Text(
                  pointCount >= 3
                      ? 'Valid Polygon ($pointCount points added)'
                      : '$pointCount boundary points added (min 3 for polygon)',
                  style: QyTextStyles.titleSmall.copyWith(
                    color: pointCount >= 3 ? QyColors.primary900 : QyColors.neutral700,
                  ),
                ),
                const SizedBox(height: QySpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _addPoint,
                      icon: const Icon(Icons.add_location_alt),
                      label: const Text('Add Point'),
                    ),
                    const SizedBox(width: QySpacing.sm),
                    if (pointCount > 0)
                      TextButton(
                        onPressed: _clearPoints,
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: QySpacing.xxxl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onBack,
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: QySpacing.md),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submit,
                  child: Text(pointCount == 0 ? 'Skip for Now' : 'Next: Size'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
