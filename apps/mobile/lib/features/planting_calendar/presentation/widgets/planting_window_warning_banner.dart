// QYENOS — PlantingWindowWarningBanner Widget
// Loop 189: Non-blocking amber banner shown when chosen start date is
// outside the crop's optimal planting window for the farm's zone.
// Suppressed for irrigated farms (irrigationAvailable: true).

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class PlantingWindowWarningBanner extends StatelessWidget {
  const PlantingWindowWarningBanner({
    super.key,
    required this.cropName,
    required this.windowLabel,
    required this.chosenMonthLabel,
    required this.onDismiss,
  });

  final String cropName;
  final String windowLabel; // e.g. "March – May"
  final String chosenMonthLabel; // e.g. "January"
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: QyColors.accent700.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: QyColors.accent700.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: QyColors.accent700,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Outside optimal planting window',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: QyColors.accent700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'The typical window for $cropName in your region is '
                  '$windowLabel. You selected $chosenMonthLabel — '
                  'this may affect your yield. You can still proceed.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF92400E),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: const Icon(
              Icons.close_rounded,
              size: 18,
              color: QyColors.accent700,
            ),
          ),
        ],
      ),
    );
  }
}
