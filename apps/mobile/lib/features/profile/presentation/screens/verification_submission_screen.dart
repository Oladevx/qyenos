// QYENOS — Profile Presentation Screens: VerificationSubmissionScreen
// Loop 066: Government ID submission flow for account verification.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';

class VerificationSubmissionScreen extends StatefulWidget {
  const VerificationSubmissionScreen({super.key});

  @override
  State<VerificationSubmissionScreen> createState() =>
      _VerificationSubmissionScreenState();
}

class _VerificationSubmissionScreenState
    extends State<VerificationSubmissionScreen> {
  bool _isLoading = false;
  bool _submitted = false;
  String _selectedDocType = 'NIN (National ID)';

  final _docTypes = [
    'NIN (National ID)',
    'Voter Card',
    'Driver\'s License',
    'International Passport',
  ];

  Future<void> _submitID() async {
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Identity Verification')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: _submitted ? _buildConfirmation() : _buildForm(),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Get Verified on QYENOS',
          style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.xs),
        Text(
          'Verified participants get a trusted checkmark on marketplace listings and contracts.',
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xxl),
        const Text(
          'Select Government ID Type',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: QySpacing.xs),
        DropdownButtonFormField<String>(
          value: _selectedDocType,
          items: _docTypes
              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
              .toList(),
          onChanged: (val) => setState(() => _selectedDocType = val!),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: QyRadius.mdAll),
          ),
        ),
        const SizedBox(height: QySpacing.xl),
        Container(
          width: double.infinity,
          height: 160,
          decoration: BoxDecoration(
            color: QyColors.neutral100,
            borderRadius: QyRadius.lgAll,
            border: Border.all(color: QyColors.neutral300),
          ),
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Document picker opened')),
              );
            },
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_outlined, size: 40, color: QyColors.primary700),
                SizedBox(height: QySpacing.sm),
                Text(
                  'Tap to snap or upload ID Document photo',
                  style: TextStyle(color: QyColors.neutral700, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        QyButton(
          label: 'Submit for Verification',
          isLoading: _isLoading,
          onPressed: _submitID,
        ),
      ],
    );
  }

  Widget _buildConfirmation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.verified, size: 64, color: QyColors.warning),
        const SizedBox(height: QySpacing.lg),
        Text(
          'Verification Under Review',
          style: QyTextStyles.headlineSmall.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.sm),
        Text(
          'Your ID document has been encrypted and submitted for review. Verification takes 1-2 business days.',
          textAlign: TextAlign.center,
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xxl),
        QyButton(
          label: 'Return to Settings',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
