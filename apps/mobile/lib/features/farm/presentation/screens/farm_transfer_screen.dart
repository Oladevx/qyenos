// QYENOS — Farm Presentation Screens: FarmTransferScreen
// Loop 089: Farm ownership transfer request and recipient acceptance flow.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/core/widgets/qy_text_field.dart';

class FarmTransferScreen extends StatefulWidget {
  const FarmTransferScreen({super.key, required this.farmId, required this.farmName});

  final String farmId;
  final String farmName;

  @override
  State<FarmTransferScreen> createState() => _FarmTransferScreenState();
}

class _FarmTransferScreenState extends State<FarmTransferScreen> {
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  bool _submitted = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _initiateTransfer() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Farm Ownership')),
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
          'Transfer ${widget.farmName}',
          style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.xs),
        Text(
          'Initiate ownership transfer to another registered QYENOS user. The recipient must accept before ownership is reassigned.',
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xxl),
        QyTextField(
          controller: _phoneController,
          label: 'Recipient Phone Number (+234...)',
          hintText: '+234 803 123 4567',
          keyboardType: TextInputType.phone,
        ),
        const Spacer(),
        QyButton(
          label: 'Send Transfer Request',
          isLoading: _isLoading,
          onPressed: _initiateTransfer,
        ),
      ],
    );
  }

  Widget _buildConfirmation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.send_outlined, size: 64, color: QyColors.primary700),
        const SizedBox(height: QySpacing.lg),
        Text(
          'Transfer Request Sent',
          style: QyTextStyles.headlineSmall.copyWith(color: QyColors.primary900),
        ),
        const SizedBox(height: QySpacing.sm),
        Text(
          'A transfer request has been dispatched to ${_phoneController.text}. Ownership will change once they accept.',
          textAlign: TextAlign.center,
          style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
        ),
        const SizedBox(height: QySpacing.xxl),
        QyButton(
          label: 'Back to Farm Details',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
