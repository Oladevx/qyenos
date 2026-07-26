// QYENOS — Auth Presentation Widgets: QyOtpInput
// Loop 031: 6-digit PIN code entry widget with auto-focus movement.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:qyenos/core/theme/design_tokens.dart';

class QyOtpInput extends StatefulWidget {
  const QyOtpInput({
    super.key,
    required this.onCompleted,
    required this.onChanged,
    this.enabled = true,
  });

  final ValueChanged<String> onCompleted;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  State<QyOtpInput> createState() => _QyOtpInputState();
}

class _QyOtpInputState extends State<QyOtpInput> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      // Pasted full code
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < 6 && i < digits.length; i++) {
        _controllers[i].text = digits[i];
      }
      _notify();
      return;
    }

    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }

    _notify();
  }

  void _notify() {
    final code = _controllers.map((c) => c.text).join();
    widget.onChanged(code);
    if (code.length == 6) {
      widget.onCompleted(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 48,
          height: 56,
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            enabled: widget.enabled,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: QyColors.primary900,
                ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            onChanged: (val) => _onDigitChanged(index, val),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(vertical: QySpacing.sm),
              border: OutlineInputBorder(
                borderRadius: QyRadius.mdAll,
                borderSide: BorderSide(color: QyColors.neutral300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: QyRadius.mdAll,
                borderSide: BorderSide(color: QyColors.primary600, width: 2),
              ),
            ),
          ),
        );
      }),
    );
  }
}
