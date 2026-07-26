// QYENOS — Buyer Onboarding Steps: BuyerBusinessProfileStep
// Loop 103: Form capturing business name, description, CAC reg number, and contact person.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';

class BuyerBusinessProfileStep extends ConsumerStatefulWidget {
  const BuyerBusinessProfileStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  ConsumerState<BuyerBusinessProfileStep> createState() => _BuyerBusinessProfileStepState();
}

class _BuyerBusinessProfileStepState extends ConsumerState<BuyerBusinessProfileStep> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _regController;
  late TextEditingController _contactController;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(buyerDraftProvider);
    _nameController = TextEditingController(text: draft.businessName);
    _descController = TextEditingController(text: draft.businessDescription ?? '');
    _regController = TextEditingController(text: draft.registrationNumber ?? '');
    _contactController = TextEditingController(text: draft.primaryContactName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _regController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _onSaveAndContinue() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(buyerDraftProvider.notifier).updateBusinessProfile(
          businessName: _nameController.text.trim(),
          businessDescription: _descController.text.trim().isNotEmpty ? _descController.text.trim() : null,
          registrationNumber: _regController.text.trim().isNotEmpty ? _regController.text.trim() : null,
          primaryContactName: _contactController.text.trim().isNotEmpty ? _contactController.text.trim() : null,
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
              'Business Details',
              style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
            ),
            const SizedBox(height: QySpacing.xs),
            Text(
              'Enter your official business name and contact information.',
              style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
            ),
            const SizedBox(height: QySpacing.xxl),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Business / Company Name *',
                hintText: 'e.g., Grand Market Supermarkets Ltd',
                prefixIcon: Icon(Icons.business),
                border: OutlineInputBorder(),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please enter your business name';
                }
                return null;
              },
            ),
            const SizedBox(height: QySpacing.lg),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Short Business Description (Optional)',
                hintText: 'Describe produce categories you buy and purchasing volume...',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: QySpacing.lg),
            TextFormField(
              controller: _regController,
              decoration: const InputDecoration(
                labelText: 'CAC / Business Registration Number (Optional)',
                hintText: 'e.g., RC123456',
                prefixIcon: Icon(Icons.verified_user_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: QySpacing.lg),
            TextFormField(
              controller: _contactController,
              decoration: const InputDecoration(
                labelText: 'Primary Contact Person Name (Optional)',
                hintText: 'e.g., Procurement Officer Name',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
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
                  child: QyButton(
                    label: 'Continue to Location',
                    onPressed: _onSaveAndContinue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
