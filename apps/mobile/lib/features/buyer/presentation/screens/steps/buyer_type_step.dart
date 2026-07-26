// QYENOS — Buyer Onboarding Steps: BuyerTypeStep
// Loop 102: Select buyer business type category with "Other" free-text input.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';

class BuyerTypeStep extends ConsumerStatefulWidget {
  const BuyerTypeStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  ConsumerState<BuyerTypeStep> createState() => _BuyerTypeStepState();
}

class _BuyerTypeStepState extends ConsumerState<BuyerTypeStep> {
  late BuyerType _selectedType;
  final _otherController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(buyerDraftProvider);
    _selectedType = draft.type;
    _otherController.text = draft.otherTypeDescription ?? '';
  }

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  void _onContinue() {
    if (_selectedType == BuyerType.other && _otherController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe your business type under "Other"'),
          backgroundColor: QyColors.error,
        ),
      );
      return;
    }

    ref.read(buyerDraftProvider.notifier).updateBuyerType(
          _selectedType,
          otherDescription: _selectedType == BuyerType.other ? _otherController.text.trim() : null,
        );
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(QySpacing.xl),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Your Buyer Category',
              style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
            ),
            const SizedBox(height: QySpacing.xs),
            Text(
              'Help farmers understand what type of business you operate.',
              style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
            ),
            const SizedBox(height: QySpacing.xxl),
            ...BuyerType.values.map((type) {
              final isSelected = _selectedType == type;
              return Container(
                margin: const EdgeInsets.only(bottom: QySpacing.md),
                decoration: BoxDecoration(
                  color: isSelected ? QyColors.primary50 : QyColors.neutral50,
                  borderRadius: QyRadius.mdAll,
                  border: Border.all(
                    color: isSelected ? QyColors.primary700 : QyColors.neutral300,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: QyRadius.mdAll,
                  child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isSelected ? QyColors.primary700 : QyColors.neutral200,
                    child: Icon(type.icon, color: isSelected ? Colors.white : QyColors.neutral700),
                  ),
                  title: Text(
                    type.displayName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? QyColors.primary900 : QyColors.neutral900,
                    ),
                  ),
                  subtitle: Text(
                    type.description,
                    style: const TextStyle(fontSize: 12, color: QyColors.neutral600),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: QyColors.primary700)
                      : const Icon(Icons.radio_button_off, color: QyColors.neutral400),
                  onTap: () => setState(() => _selectedType = type),
                ),
              ),
            );
            }),
            if (_selectedType == BuyerType.other) ...[
              const SizedBox(height: QySpacing.md),
              TextFormField(
                controller: _otherController,
                decoration: const InputDecoration(
                  labelText: 'Specify your business type *',
                  hintText: 'e.g., Agricultural Exporter Agency or Institution',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: QySpacing.xxxl),
            QyButton(
              label: 'Continue to Business Profile',
              onPressed: _onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
