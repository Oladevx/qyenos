// QYENOS — Contract Farming Presentation: SignatureCaptureStep
// Loop 286: Typed name confirmation step prior to contract acceptance with non-legally-binding disclosure.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class SignatureCaptureStep extends StatefulWidget {
  const SignatureCaptureStep({
    super.key,
    required this.onSigned,
  });

  final ValueChanged<String> onSigned;

  @override
  State<SignatureCaptureStep> createState() => _SignatureCaptureStepState();
}

class _SignatureCaptureStepState extends State<SignatureCaptureStep> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('E-Signature Acceptance Confirmation'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(QySpacing.sm),
            decoration: BoxDecoration(
              color: QyColors.primary50,
              borderRadius: QyRadius.smAll,
              border: Border.all(color: QyColors.primary200),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: QyColors.primary900),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Disclosure: This typed confirmation serves as an in-app ceremonial agreement confirmation, not a formal third-party legal e-signature.',
                    style: QyTextStyles.bodySmall.copyWith(color: QyColors.primary900),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: QySpacing.md),
          Text('Type Full Name to Sign:', style: QyTextStyles.labelMedium),
          const SizedBox(height: QySpacing.xs),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(hintText: 'e.g. Musa Ibrahim'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isNotEmpty) {
              Navigator.pop(context);
              widget.onSigned(name);
            }
          },
          child: const Text('Confirm & Accept'),
        ),
      ],
    );
  }
}
