// QYENOS — Farm Onboarding Steps: Size Step
// Loop 080: Hectares/Acres size input step with unit toggle.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_text_field.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

class FarmSizeStep extends ConsumerStatefulWidget {
  const FarmSizeStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  ConsumerState<FarmSizeStep> createState() => _FarmSizeStepState();
}

class _FarmSizeStepState extends ConsumerState<FarmSizeStep> {
  late TextEditingController _sizeController;
  late String _unitPreference;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(farmDraftProvider);
    _sizeController = TextEditingController(text: draft.sizeHectares.toString());
    _unitPreference = draft.sizeUnitPreference;
  }

  @override
  void dispose() {
    _sizeController.dispose();
    super.dispose();
  }

  void _submit() {
    final val = double.tryParse(_sizeController.text.trim());
    if (val == null || val <= 0) {
      setState(() => _errorText = 'Enter a valid positive farm size');
      return;
    }

    // Convert acres to hectares if user typed in acres (1 acre = 0.404686 hectares)
    final canonicalHectares = _unitPreference == 'acres' ? val * 0.404686 : val;

    ref.read(farmDraftProvider.notifier).updateSize(canonicalHectares, _unitPreference);
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(QySpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Farm Size & Land Area',
            style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Enter the cultivated or total size of your farm.',
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
          ),
          const SizedBox(height: QySpacing.xxl),
          Row(
            children: [
              Expanded(
                child: QyTextField(
                  controller: _sizeController,
                  label: 'Farm Size *',
                  keyboardType: TextInputType.number,
                  errorText: _errorText,
                ),
              ),
              const SizedBox(width: QySpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Unit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  ToggleButtons(
                    isSelected: [
                      _unitPreference == 'hectares',
                      _unitPreference == 'acres',
                    ],
                    onPressed: (index) {
                      setState(() {
                        _unitPreference = index == 0 ? 'hectares' : 'acres';
                      });
                    },
                    borderRadius: QyRadius.mdAll,
                    selectedColor: Colors.white,
                    fillColor: QyColors.primary700,
                    children: const [
                      Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('Hectares')),
                      Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('Acres')),
                    ],
                  ),
                ],
              ),
            ],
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
                  child: const Text('Next: Review'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
