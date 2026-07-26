// QYENOS — Farm Onboarding Steps: Name & Type Step
// Loop 077: First step capturing farm name and type taxonomy selection.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_text_field.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

class FarmNameTypeStep extends ConsumerStatefulWidget {
  const FarmNameTypeStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  ConsumerState<FarmNameTypeStep> createState() => _FarmNameTypeStepState();
}

class _FarmNameTypeStepState extends ConsumerState<FarmNameTypeStep> {
  late TextEditingController _nameController;
  late FarmType _selectedType;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(farmDraftProvider);
    _nameController = TextEditingController(text: draft.name);
    _selectedType = draft.type;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Farm name is required');
      return;
    }

    ref.read(farmDraftProvider.notifier).updateNameAndType(name, _selectedType);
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
            'Name & Type of Farm',
            style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Give your farm a distinct name and select its operational model.',
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
          ),
          const SizedBox(height: QySpacing.xxl),
          QyTextField(
            controller: _nameController,
            label: 'Farm Name *',
            hintText: 'e.g. Kano Green Farms',
            errorText: _errorText,
          ),
          const SizedBox(height: QySpacing.xl),
          const Text(
            'Select Farm Type *',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: QySpacing.sm),
          ...FarmType.values.map((type) {
            final isSelected = _selectedType == type;
            return Container(
              margin: const EdgeInsets.only(bottom: QySpacing.md),
              decoration: BoxDecoration(
                color: isSelected ? QyColors.primary50 : Colors.white,
                borderRadius: QyRadius.mdAll,
                border: Border.all(
                  color: isSelected ? QyColors.primary700 : QyColors.neutral300,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ListTile(
                title: Text(
                  type.displayName,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: QyColors.primary900,
                  ),
                ),
                subtitle: Text(type.description),
                trailing: isSelected
                    ? const Icon(Icons.check_circle, color: QyColors.primary700)
                    : null,
                onTap: () => setState(() => _selectedType = type),
              ),
            );
          }),
          const SizedBox(height: QySpacing.xxl),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text('Next: Location'),
            ),
          ),
        ],
      ),
    );
  }
}
