// QYENOS — Buyer Presentation Screens: BuyerBusinessVerificationScreen
// Loop 104: CAC registration document / Tax ID upload for Business Verification Badge.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';

class BuyerBusinessVerificationScreen extends ConsumerStatefulWidget {
  const BuyerBusinessVerificationScreen({super.key});

  @override
  ConsumerState<BuyerBusinessVerificationScreen> createState() =>
      _BuyerBusinessVerificationScreenState();
}

class _BuyerBusinessVerificationScreenState
    extends ConsumerState<BuyerBusinessVerificationScreen> {
  String? _selectedDocumentName;
  bool _isUploading = false;
  bool _isSubmitted = false;

  void _pickDocument() {
    setState(() {
      _selectedDocumentName = 'CAC_Registration_Cert.pdf';
    });
  }

  Future<void> _submitVerification() async {
    if (_selectedDocumentName == null) return;
    setState(() => _isUploading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    setState(() {
      _isUploading = false;
      _isSubmitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Verification'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: _isSubmitted ? _buildConfirmation() : _buildForm(),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Verify Your Business Identity',
          style: QyTextStyles.headlineSmall.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.xs),
        Text(
          'Upload your CAC Certificate or Tax Identification document to earn the "Verified Business" badge for farmer trust.',
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xxl),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(QySpacing.xxl),
          decoration: BoxDecoration(
            color: QyColors.neutral100,
            borderRadius: QyRadius.lgAll,
            border: Border.all(color: QyColors.neutral300),
          ),
          child: Column(
            children: [
              const Icon(Icons.picture_as_pdf_outlined, size: 56, color: QyColors.primary700),
              const SizedBox(height: QySpacing.md),
              Text(
                _selectedDocumentName ?? 'No Business Document Selected',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: QySpacing.sm),
              OutlinedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: Text(_selectedDocumentName == null ? 'Select PDF or Image' : 'Change File'),
                onPressed: _pickDocument,
              ),
            ],
          ),
        ),
        const Spacer(),
        QyButton(
          label: 'Submit Business Verification Document',
          isLoading: _isUploading,
          onPressed: _selectedDocumentName != null ? _submitVerification : null,
        ),
      ],
    );
  }

  Widget _buildConfirmation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.verified_outlined, size: 64, color: QyColors.warning),
        const SizedBox(height: QySpacing.lg),
        Text(
          'Verification Under Review',
          style: QyTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: QySpacing.sm),
        Text(
          'Your business registration documents have been submitted. Review takes 24–48 hours.',
          textAlign: TextAlign.center,
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xxl),
        QyButton(
          label: 'Return to Dashboard',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
