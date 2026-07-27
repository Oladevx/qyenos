// QYENOS — Auth Presentation Widgets: QyPhoneInput
// Loop 031: Country code picker + formatted phone number text entry.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';

class QyCountryCode {
  const QyCountryCode({required this.name, required this.code, required this.flag});
  final String name;
  final String code;
  final String flag;
}

const List<QyCountryCode> kSupportedCountries = [
  QyCountryCode(name: 'Nigeria', code: '+234', flag: '🇳🇬'),
  QyCountryCode(name: 'Ghana', code: '+233', flag: '🇬🇭'),
  QyCountryCode(name: 'Kenya', code: '+254', flag: '🇰🇪'),
  QyCountryCode(name: 'South Africa', code: '+27', flag: '🇿🇦'),
];

class QyPhoneInput extends StatefulWidget {
  const QyPhoneInput({
    super.key,
    required this.selectedCountryCode,
    required this.phoneNumber,
    required this.onCountryChanged,
    required this.onPhoneNumberChanged,
    this.enabled = true,
  });

  final String selectedCountryCode;
  final String phoneNumber;
  final ValueChanged<String> onCountryChanged;
  final ValueChanged<String> onPhoneNumberChanged;
  final bool enabled;

  @override
  State<QyPhoneInput> createState() => _QyPhoneInputState();
}

class _QyPhoneInputState extends State<QyPhoneInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.phoneNumber);
  }

  @override
  void didUpdateWidget(covariant QyPhoneInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.phoneNumber != _controller.text) {
      _controller.text = widget.phoneNumber;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: widget.phoneNumber.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentCountry = kSupportedCountries.firstWhere(
      (c) => c.code == widget.selectedCountryCode,
      orElse: () => kSupportedCountries.first,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.neutral300),
      ),
      child: Row(
        children: [
          // Country Code Dropdown
          Padding(
            padding: const EdgeInsets.only(left: QySpacing.md),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentCountry.code,
                items: kSupportedCountries.map((c) {
                  return DropdownMenuItem<String>(
                    value: c.code,
                    child: Text(
                      '${c.flag} ${c.code}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: QyColors.neutral900,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  );
                }).toList(),
                onChanged: widget.enabled
                    ? (val) {
                        if (val != null) widget.onCountryChanged(val);
                      }
                    : null,
              ),
            ),
          ),
          const SizedBox(
            height: 24,
            child: VerticalDivider(color: QyColors.neutral300, width: 1),
          ),
          // Phone Number Input Field
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: widget.enabled,
              keyboardType: TextInputType.phone,
              onChanged: widget.onPhoneNumberChanged,
              decoration: const InputDecoration(
                hintText: '803 123 4567',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: QySpacing.md,
                  vertical: QySpacing.lg,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
