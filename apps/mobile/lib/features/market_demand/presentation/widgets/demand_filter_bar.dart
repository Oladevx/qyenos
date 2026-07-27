// QYENOS — DemandFilterBar Widget
// Loop 198 & 211: Filter controls for crop, price, and radius.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class DemandFilterBar extends StatelessWidget {
  const DemandFilterBar({
    super.key,
    required this.selectedCropId,
    required this.selectedRadiusKm,
    required this.onCropChanged,
    required this.onRadiusChanged,
  });

  final String? selectedCropId;
  final double selectedRadiusKm;
  final ValueChanged<String?> onCropChanged;
  final ValueChanged<double> onRadiusChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          FilterChip(
            selected: selectedCropId == null,
            label: const Text('All Crops'),
            onSelected: (_) => onCropChanged(null),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: selectedCropId == 'maize',
            label: const Text('🌽 Maize'),
            onSelected: (_) => onCropChanged('maize'),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: selectedCropId == 'rice',
            label: const Text('🌾 Rice'),
            onSelected: (_) => onCropChanged('rice'),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: selectedCropId == 'cassava',
            label: const Text('🍠 Cassava'),
            onSelected: (_) => onCropChanged('cassava'),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: selectedCropId == 'tomato',
            label: const Text('🍅 Tomato'),
            onSelected: (_) => onCropChanged('tomato'),
          ),
        ],
      ),
    );
  }
}
