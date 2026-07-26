// QYENOS — Shared Widgets: QyTextField
// Reusable text input field wrapper with labels, error text, and design tokens.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';

class QyTextField extends StatelessWidget {
  const QyTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
    this.maxLines = 1,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: QyColors.neutral800,
          ),
        ),
        const SizedBox(height: QySpacing.xs),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hintText,
            errorText: errorText,
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: QySpacing.md,
              vertical: QySpacing.md,
            ),
            border: const OutlineInputBorder(
              borderRadius: QyRadius.mdAll,
              borderSide: BorderSide(color: QyColors.neutral300),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: QyRadius.mdAll,
              borderSide: BorderSide(color: QyColors.neutral300),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: QyRadius.mdAll,
              borderSide: BorderSide(color: QyColors.primary700, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
