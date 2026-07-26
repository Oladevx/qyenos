// QYENOS — Auth Presentation Widgets: ResendCodeTimer
// Loop 031: 60-second cooldown timer enabling OTP resend code flow.

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class ResendCodeTimer extends StatefulWidget {
  const ResendCodeTimer({
    super.key,
    required this.onResend,
    this.seconds = 60,
  });

  final VoidCallback onResend;
  final int seconds;

  @override
  State<ResendCodeTimer> createState() => _ResendCodeTimerState();
}

class _ResendCodeTimerState extends State<ResendCodeTimer> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.seconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _remainingSeconds = widget.seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_remainingSeconds > 0) {
      return Text(
        'Resend code in ${_remainingSeconds}s',
        style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral500),
      );
    }

    return TextButton(
      onPressed: () {
        _startTimer();
        widget.onResend();
      },
      child: Text(
        'Resend Code',
        style: QyTextStyles.labelLarge.copyWith(
          color: QyColors.primary700,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
