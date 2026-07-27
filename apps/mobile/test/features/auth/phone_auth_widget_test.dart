// QYENOS — Loop 031 Widget Tests: Phone Auth Flow & Widgets
// Tests country code defaults, formatted phone input, and OTP 6-box input layout.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qyenos/features/auth/presentation/widgets/qy_otp_input.dart';
import 'package:qyenos/features/auth/presentation/widgets/qy_phone_input.dart';
import 'package:qyenos/features/auth/presentation/widgets/resend_code_timer.dart';

void main() {
  group('QyPhoneInput Widget', () {
    testWidgets('renders country code picker defaulting to +234 (Nigeria)', (tester) async {
      String selectedCode = '+234';
      String phone = '';
      final controller = TextEditingController(text: phone);
      final focusNode = FocusNode();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QyPhoneInput(
              controller: controller,
              focusNode: focusNode,
              selectedCountryCode: selectedCode,
              onCountryChanged: (code) => selectedCode = code,
              onPhoneNumberChanged: (phoneNum) => phone = phoneNum,
            ),
          ),
        ),
      );

      expect(find.text('🇳🇬 +234'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      controller.dispose();
      focusNode.dispose();
    });
  });

  group('QyOtpInput Widget', () {
    testWidgets('renders 6 pin entry text fields for 6-digit code', (tester) async {
      String completedCode = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QyOtpInput(
              onChanged: (_) {},
              onCompleted: (code) => completedCode = code,
            ),
          ),
        ),
      );

      expect(find.byType(TextField), findsNWidgets(6));
      expect(completedCode, isEmpty);
    });
  });

  group('ResendCodeTimer Widget', () {
    testWidgets('displays remaining cooldown seconds', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResendCodeTimer(
              seconds: 10,
              onResend: () {},
            ),
          ),
        ),
      );

      expect(find.text('Resend code in 10s'), findsOneWidget);
    });
  });
}
