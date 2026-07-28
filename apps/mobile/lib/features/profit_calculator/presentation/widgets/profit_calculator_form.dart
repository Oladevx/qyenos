// QYENOS — Profit Calculator Presentation: ProfitCalculatorForm
// Loop 227: Interactive form controls for crop selection, farm size slider, custom price/cost overrides.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/profit_calculator_input.dart';

class ProfitCalculatorForm extends StatelessWidget {
  const ProfitCalculatorForm({
    super.key,
    required this.crops,
    required this.selectedCrop,
    required this.input,
    required this.onCropChanged,
    required this.onHectaresChanged,
    required this.onPriceOverrideChanged,
    required this.onCostOverrideChanged,
    required this.onResetToDefaults,
  });

  final List<Crop> crops;
  final Crop selectedCrop;
  final ProfitCalculatorInput input;
  final ValueChanged<Crop> onCropChanged;
  final ValueChanged<double> onHectaresChanged;
  final ValueChanged<double?> onPriceOverrideChanged;
  final ValueChanged<double?> onCostOverrideChanged;
  final VoidCallback onResetToDefaults;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Crop Picker
        Text('Select Target Crop', style: QyTextStyles.labelLarge),
        const SizedBox(height: QySpacing.xs),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: QySpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: QyRadius.mdAll,
            border: Border.all(color: QyColors.neutral300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedCrop.id,
              isExpanded: true,
              items: crops.map((c) {
                return DropdownMenuItem<String>(
                  value: c.id,
                  child: Text(c.name, style: QyTextStyles.bodyLarge),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  final matched = crops.firstWhere((c) => c.id == val);
                  onCropChanged(matched);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: QySpacing.lg),

        // Farm Size Slider
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Farm Size (Hectares)', style: QyTextStyles.labelLarge),
            Text(
              '${input.farmSizeHectares.toStringAsFixed(1)} ha',
              style: QyTextStyles.titleMedium.copyWith(color: QyColors.primary700, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: input.farmSizeHectares.clamp(0.5, 50.0),
          min: 0.5,
          max: 50.0,
          divisions: 99,
          activeColor: QyColors.primary600,
          label: '${input.farmSizeHectares.toStringAsFixed(1)} ha',
          onChanged: onHectaresChanged,
        ),
        const SizedBox(height: QySpacing.lg),

        // Custom Price Override Field
        _OverrideField(
          label: 'Market Price Override (NGN/kg)',
          hint: 'Reference: ₦${selectedCrop.typicalYieldPerHectare > 0 ? "200" : "200"}',
          isOverridden: input.customPricePerKg != null,
          value: input.customPricePerKg?.toStringAsFixed(0) ?? '',
          onChanged: (val) {
            final parsed = double.tryParse(val);
            onPriceOverrideChanged(parsed);
          },
          onClear: () => onPriceOverrideChanged(null),
        ),
        const SizedBox(height: QySpacing.md),

        // Custom Cost Override Field
        _OverrideField(
          label: 'Input Cost Override (NGN/ha)',
          hint: 'Platform estimate: ₦${selectedCrop.typicalInputCostPerHectare.round()}',
          isOverridden: input.customInputCostPerHectare != null,
          value: input.customInputCostPerHectare?.toStringAsFixed(0) ?? '',
          onChanged: (val) {
            final parsed = double.tryParse(val);
            onCostOverrideChanged(parsed);
          },
          onClear: () => onCostOverrideChanged(null),
        ),
        const SizedBox(height: QySpacing.lg),

        // Reset CTA if overridden
        if (input.hasCustomOverrides)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Reset to Platform Estimates'),
              style: TextButton.styleFrom(foregroundColor: QyColors.neutral700),
              onPressed: onResetToDefaults,
            ),
          ),
      ],
    );
  }
}

class _OverrideField extends StatelessWidget {
  const _OverrideField({
    required this.label,
    required this.hint,
    required this.isOverridden,
    required this.value,
    required this.onChanged,
    required this.onClear,
  });

  final String label;
  final String hint;
  final bool isOverridden;
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(QySpacing.md),
      decoration: BoxDecoration(
        color: isOverridden ? QyColors.accentGold.withOpacity(0.1) : Colors.white,
        borderRadius: QyRadius.mdAll,
        border: Border.all(
          color: isOverridden ? QyColors.accentGold : QyColors.neutral300,
          width: isOverridden ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: QyTextStyles.labelMedium),
              if (isOverridden)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: const BoxDecoration(
                    color: QyColors.accentGold,
                    borderRadius: QyRadius.smAll,
                  ),
                  child: Text(
                    'Custom Override',
                    style: QyTextStyles.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: QySpacing.xs),
          TextFormField(
            initialValue: value,
            keyboardType: TextInputType.number,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              suffixIcon: isOverridden
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: onClear,
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: QySpacing.md, vertical: QySpacing.sm),
              border: OutlineInputBorder(borderRadius: QyRadius.smAll),
            ),
          ),
        ],
      ),
    );
  }
}
