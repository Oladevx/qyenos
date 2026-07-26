// QYENOS — Soil Presentation Widgets: SoilSourceBadge
// Loop 133: Prominent source badge distinguishing manual lab tests from regional estimates.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/soil/domain/entities/soil_profile.dart';

class SoilSourceBadge extends StatelessWidget {
  const SoilSourceBadge({
    super.key,
    required this.source,
  });

  final SoilSource source;

  @override
  Widget build(BuildContext context) {
    final isManual = source == SoilSource.manual;
    final color = isManual ? QyColors.success : QyColors.warning;
    final text = isManual
        ? 'Manual Lab Test Data'
        : 'Regional Soil Estimate (Default)';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isManual ? Icons.verified : Icons.help_outline,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
